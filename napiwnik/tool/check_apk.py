#!/usr/bin/env python3
# Kontrola APK RITMO (A2). Tylko odczyt, bez sekretow. Uzycie: check_apk.py APK APPLICATION_ID eq:N|gt:N
import glob, os, re, subprocess, sys, zipfile

APK, EXPECTED_ID, VERSION_RULE = sys.argv[1], sys.argv[2], sys.argv[3]
FACTS_OUT = os.environ.get("FACTS_OUT", "facts.env")
DOMAINS = ["root", "file", "database", "sharedpref", "external",
           "device_root", "device_file", "device_database", "device_sharedpref"]
PATH_VALUE = "."
errors, facts, notes, dumps = [], {}, [], []


def vkey(p):
    return [int(x) if x.isdigit() else 0 for x in re.split(r"[.\-]", os.path.basename(p))]


builds = sorted(glob.glob(os.path.join(os.environ["ANDROID_HOME"], "build-tools", "*")), key=vkey)
AAPT2 = os.path.join(builds[-1], "aapt2")


def aapt(*args):
    r = subprocess.run([AAPT2] + list(args), capture_output=True, text=True)
    if r.returncode != 0:
        errors.append("aapt2 %s zwrocil kod %d" % (" ".join(args[:2]), r.returncode))
    dumps.append(("aapt2 " + " ".join(args[:3]), r.stdout))
    return r.stdout


def parse_tree(text):
    root, stack = None, []
    for line in text.splitlines():
        m = re.match(r"^(\s*)E: (\S+)", line)
        if m:
            ind = len(m.group(1))
            node = {"name": m.group(2), "attrs": {}, "children": []}
            while stack and stack[-1][0] >= ind:
                stack.pop()
            if stack:
                stack[-1][1]["children"].append(node)
            elif root is None:
                root = node
            stack.append((ind, node))
            continue
        m = re.match(r"^\s*A: (?:[^=\s]*:)?([A-Za-z_][\w.-]*)(?:\(0x[0-9a-fA-F]+\))?=(.*)$", line)
        if m and stack:
            stack[-1][1]["attrs"][m.group(1)] = m.group(2).strip()
    return root


def sval(v):
    m = re.match(r'^"((?:[^"\\]|\\.)*)"', v or "")
    return m.group(1) if m else (v or "")


def bval(v):
    if v is None:
        return None
    if re.match(r"^(true\b|\(type 0x12\)0xffffffff)", v):
        return True
    if re.match(r"^(false\b|\(type 0x12\)0x0\b)", v):
        return False
    return None


def ref_of(v):
    m = re.match(r"^@(?:0x([0-9a-fA-F]+)|(\w+)/(\w+))", v or "")
    if not m:
        return None
    if m.group(1):
        return ("id", int(m.group(1), 16))
    return ("name", "%s/%s" % (m.group(2), m.group(3)))


def check_excludes(node, where):
    kids = node["children"]
    if len(kids) != len(DOMAINS):
        errors.append("%s: oczekiwano %d wpisow, jest %d" % (where, len(DOMAINS), len(kids)))
    domains = []
    for k in kids:
        if k["name"] != "exclude":
            errors.append("%s: niedozwolony element <%s> (tylko exclude)" % (where, k["name"]))
            continue
        if set(k["attrs"].keys()) != {"domain", "path"}:
            errors.append("%s: exclude ma atrybuty %s" % (where, sorted(k["attrs"].keys())))
        if sval(k["attrs"].get("path")) != PATH_VALUE:
            errors.append("%s: path=%r zamiast %r" % (where, sval(k["attrs"].get("path")), PATH_VALUE))
        domains.append(sval(k["attrs"].get("domain")))
    if sorted(domains) != sorted(DOMAINS):
        errors.append("%s: domeny %s != oczekiwane %s" % (where, sorted(domains), sorted(DOMAINS)))
    if node["attrs"]:
        errors.append("%s: sekcja ma niespodziewane atrybuty %s" % (where, sorted(node["attrs"].keys())))


# 1. identyfikator, wersja, debuggable (badging)
badging = aapt("dump", "badging", APK)
pk = re.search(r"^package: name='([^']*)' versionCode='([^']*)'", badging, re.M)
app_id = re.sub(r"[^A-Za-z0-9._]", "", pk.group(1))[:80] if pk else ""
version_code = re.sub(r"[^0-9]", "", pk.group(2))[:12] if pk else ""
facts["application_id"], facts["version_code"] = app_id, version_code
if app_id != EXPECTED_ID:
    errors.append("applicationId=%r zamiast %r" % (app_id, EXPECTED_ID))
kind, _, num = VERSION_RULE.partition(":")
if not version_code or not num.isdigit():
    errors.append("brak versionCode lub zla regula %r" % VERSION_RULE)
elif kind == "eq" and int(version_code) != int(num):
    errors.append("versionCode=%s != %s" % (version_code, num))
elif kind == "gt" and int(version_code) <= int(num):
    errors.append("versionCode=%s nie jest wiekszy niz %s" % (version_code, num))
elif kind not in ("eq", "gt"):
    errors.append("nieznana regula wersji %r" % VERSION_RULE)

# 2. manifest: allowBackup, debuggable, backupAgent, odwolania do regul
mtree = parse_tree(aapt("dump", "xmltree", "--file", "AndroidManifest.xml", APK))
app = None
if mtree and mtree["name"] == "manifest":
    app = next((c for c in mtree["children"] if c["name"] == "application"), None)
if app is None:
    errors.append("manifest: brak elementu <application>")
    app = {"attrs": {}, "children": []}
a = app["attrs"]
ab = bval(a.get("allowBackup"))
facts["allow_backup"] = "not-set" if "allowBackup" not in a else ("true" if ab is True else "false" if ab is False else "unknown")
if ab is not False:
    errors.append("allowBackup=%s (oczekiwano false)" % facts["allow_backup"])
dbg_attr = bval(a.get("debuggable"))
dbg = ("application-debuggable" in badging) or (dbg_attr is True)
facts["debuggable"] = "true" if dbg else "false"
if dbg:
    errors.append("debuggable=true")
if "backupAgent" in a:
    errors.append("manifest ma atrybut backupAgent")

# 3. tabela zasobow
entries, cur = {}, None
for line in aapt("dump", "resources", APK).splitlines():
    m = re.match(r"^\s*resource (0x[0-9a-fA-F]+) (?:[\w.]+:)?xml/(\w+)", line)
    if m:
        cur = m.group(2)
        entries[cur] = {"id": int(m.group(1), 16), "files": []}
        continue
    if re.match(r"^\s*resource ", line):
        cur = None
        continue
    m = re.search(r"\(file\) (\S+) type=XML", line)
    if m and cur:
        entries[cur]["files"].append(m.group(1))

names = zipfile.ZipFile(APK).namelist()


def load_rules(attr, res_name, root_name):
    r = ref_of(a.get(attr))
    if r is None:
        errors.append("manifest: brak lub zly atrybut %s (%s)" % (attr, a.get(attr)))
        return None
    ent = entries.get(res_name)
    if not ent:
        errors.append("zasob xml/%s nie istnieje w tabeli zasobow" % res_name)
        return None
    if (r[0] == "id" and r[1] != ent["id"]) or (r[0] == "name" and r[1] != "xml/" + res_name):
        errors.append("%s wskazuje %s, a xml/%s ma id 0x%08x" % (attr, r[1], res_name, ent["id"]))
    if not ent["files"]:
        errors.append("zasob xml/%s nie ma pliku w APK" % res_name)
        return None
    trees = []
    for f in ent["files"]:
        if f not in names:
            errors.append("plik %s z tabeli zasobow nie istnieje w APK" % f)
            continue
        t = parse_tree(aapt("dump", "xmltree", "--file", f, APK))
        if t is None or t["name"] != root_name:
            errors.append("%s: element glowny %r zamiast %r" % (f, t and t["name"], root_name))
            continue
        trees.append((f, t))
    return trees


dx = load_rules("dataExtractionRules", "data_extraction_rules", "data-extraction-rules")
for f, t in (dx or []):
    secs = sorted(c["name"] for c in t["children"])
    if secs != ["cloud-backup", "device-transfer"]:
        errors.append("%s: sekcje %s (oczekiwano cloud-backup i device-transfer)" % (f, secs))
    for c in t["children"]:
        if c["name"] in ("cloud-backup", "device-transfer"):
            check_excludes(c, "%s/%s" % (f, c["name"]))
    if t["attrs"]:
        errors.append("%s: element glowny ma atrybuty" % f)
fb = load_rules("fullBackupContent", "backup_rules", "full-backup-content")
for f, t in (fb or []):
    check_excludes(t, f)

facts["backup_rules"] = "ok" if not errors else "fail"

with open(FACTS_OUT, "w") as fh:
    for k in sorted(facts):
        fh.write("%s=%s\n" % (k, facts[k]))
for k in sorted(facts):
    print("FAKT %s=%s" % (k, facts[k]))
if errors:
    for e in errors:
        print("BLAD: " + e)
    for title, txt in dumps[:6]:
        print("--- %s (poczatek) ---" % title)
        print("\n".join(txt.splitlines()[:40]))
    sys.exit(1)
print("OK: applicationId, wersja, allowBackup=false, debuggable=false, reguly XML (9 domen, path=.) poprawne")
