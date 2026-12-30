#!/usr/bin/env python3
"""Comprehensive static audit for OMNIOS (runs on Linux without Xcode)."""
import json, os, re, struct, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
errors = []
warnings = []

def strip_swift_strings_and_comments(code: str) -> str:
    out = []
    i = 0
    n = len(code)
    while i < n:
        c = code[i]
        # line comment
        if c == '/' and i + 1 < n and code[i+1] == '/':
            while i < n and code[i] != '\n':
                i += 1
            continue
        # block comment
        if c == '/' and i + 1 < n and code[i+1] == '*':
            i += 2
            depth = 1
            while i < n and depth > 0:
                if code[i] == '/' and i + 1 < n and code[i+1] == '*':
                    depth += 1; i += 2
                elif code[i] == '*' and i + 1 < n and code[i+1] == '/':
                    depth -= 1; i += 2
                else:
                    i += 1
            continue
        # multiline string
        if code[i:i+3] == '"""':
            i += 3
            while i < n and code[i:i+3] != '"""':
                if code[i] == '\\' and i + 1 < n:
                    if code[i+1] == '(':
                        # keep interpolation parens loosely
                        i += 2
                        continue
                    i += 2
                    continue
                if code[i] == '\n':
                    out.append('\n')
                i += 1
            i += 3
            continue
        # normal string
        if c == '"':
            i += 1
            while i < n and code[i] != '"':
                if code[i] == '\\' and i + 1 < n:
                    if code[i+1] == '(':
                        # handle simple nested string interpolation
                        i += 2
                        pdepth = 1
                        while i < n and pdepth > 0:
                            if code[i] == '"':
                                i += 1
                                while i < n and code[i] != '"':
                                    if code[i] == '\\': i += 2
                                    else: i += 1
                                i += 1
                                continue
                            if code[i] == '(': pdepth += 1
                            elif code[i] == ')': pdepth -= 1
                            i += 1
                        continue
                    i += 2
                    continue
                i += 1
            i += 1
            continue
        out.append(c)
        i += 1
    return ''.join(out)

swift_files = sorted(list((ROOT / "OMNIOS").rglob("*.swift")) + list((ROOT / "OMNIOSWidgets").rglob("*.swift")) + list((ROOT / "Tests").rglob("*.swift")))
total_lines = 0
declared_types = {}

for path in swift_files:
    rel = path.relative_to(ROOT)
    text = path.read_text(encoding="utf-8")
    total_lines += len(text.splitlines())

    clean = strip_swift_strings_and_comments(text)
    pairs = {'{': '}', '(': ')', '[': ']'}
    stack = []
    for ch in clean:
        if ch in pairs:
            stack.append((ch, pairs[ch]))
        elif ch in pairs.values():
            if not stack or stack[-1][1] != ch:
                errors.append(f"Bracket mismatch in {rel}: unexpected '{ch}'")
                break
            stack.pop()
    if stack:
        errors.append(f"Unclosed bracket(s) in {rel}: {[s[0] for s in stack[:5]]}")

    # Check secret/API-key/network hygiene
    for pat, msg in [
        (r"TODO|FIXME|HACK", "contains TODO/FIXME"),
        (r"api[_-]?key\s*=\s*\"[A-Za-z0-9]", "possible hardcoded API key"),
        (r"URLSession\.shared", "unexpected background URLSession call"),
        (r"\bprint\(", "contains raw print() call"),
    ]:
        if re.search(pat, text, re.IGNORECASE if "TODO" in pat else 0):
            warnings.append(f"{rel}: {msg}")

    # Collect top-level public/internal types to catch duplicates
    for m in re.finditer(r"^(?:public |final |@MainActor )*(?:struct|class|enum|actor|protocol)\s+([A-Z][A-Za-z0-9_]*)", text, re.MULTILINE):
        tname = m.group(1)
        if tname in declared_types and not str(rel).startswith("Tests"):
            errors.append(f"Duplicate top-level type '{tname}' in {rel} and {declared_types[tname]}")
        declared_types[tname] = str(rel)

    # Check SwiftUI files calling MainActor snapshot() in property initializer
    if re.search(r"@State private var .* = DiagnosticsService\.snapshot\(\)", text):
        warnings.append(f"{rel}: calls DiagnosticsService.snapshot() directly inside @State initializer (safe in Xcode 16 @MainActor View, verify!)")

# Check ModuleRoute coverage
md_text = (ROOT / "OMNIOS/Core/ModuleRegistry/ModuleDescriptor.swift").read_text()
m_enum = re.search(r"public enum ModuleRoute[^{]*\{(.*?)\}", md_text, re.DOTALL)
routes = []
for line in m_enum.group(1).splitlines():
    line = re.sub(r"//.*", "", line).strip()
    if line.startswith("case "):
        for r in line[5:].split(","):
            r = r.strip()
            if r:
                routes.append(r)

router_text = (ROOT / "OMNIOS/App/ModuleRouterView.swift").read_text()
catalog_text = (ROOT / "OMNIOS/Core/ModuleRegistry/DivisionCatalog.swift").read_text()

for r in routes:
    if f"case .{r}:" not in router_text:
        errors.append(f"ModuleRoute '.{r}' not handled in ModuleRouterView.swift")
    if f"route: .{r}," not in catalog_text and f"route: .{r}\n" not in catalog_text:
        errors.append(f"ModuleRoute '.{r}' not registered in DivisionCatalog.swift")

div_nums = [int(x) for x in re.findall(r"divisionNumber:\s*(\d+)", catalog_text)]
div_ids = re.findall(r'id:\s*"(div[^"]+)"', catalog_text)
if sorted(div_nums) != list(range(1, 69)):
    errors.append(f"Division numbers mismatch: expected 1..68, got count={len(div_nums)}, missing={set(range(1,69))-set(div_nums)}")
if len(set(div_ids)) != len(div_ids):
    errors.append("Duplicate division IDs in DivisionCatalog.swift")

# Check SwiftData @Model registration
models_text = (ROOT / "OMNIOS/Core/Database/SwiftDataModels.swift").read_text()
pers_text = (ROOT / "OMNIOS/Core/Database/PersistenceService.swift").read_text()
models = re.findall(r"@Model\s+public final class\s+([A-Za-z0-9_]+)", models_text)
for m in models:
    if f"{m}.self" not in pers_text:
        errors.append(f"SwiftData model '{m}' missing from OMNIOSPersistence.schema")

# Check Periodic Table element count
ref_text = (ROOT / "OMNIOS/Core/Utilities/ReferenceLibrary.swift").read_text()
el_ids = [int(x) for x in re.findall(r"\.init\(id:\s*(\d+),\s*symbol:", ref_text)]
if el_ids != list(range(1, 119)):
    errors.append(f"Periodic table mismatch: got {len(el_ids)} elements")

# Check JSON files
for jf in list(ROOT.rglob("*.json")):
    try:
        json.loads(jf.read_text(encoding="utf-8"))
    except Exception as e:
        errors.append(f"Invalid JSON in {jf.relative_to(ROOT)}: {e}")

# Check PNG icon
icon_path = ROOT / "OMNIOS/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"
if icon_path.exists():
    b = icon_path.read_bytes()
    if b[:8] != b"\x89PNG\r\n\x1a\n":
        errors.append("AppIcon-1024.png invalid PNG signature")
    else:
        w, h, bit_depth, color_type = struct.unpack(">IIBB", b[16:26])
        if (w, h, color_type) != (1024, 1024, 2):
            errors.append(f"AppIcon-1024.png unexpected header: {w}x{h} color_type={color_type} (want 1024x1024 RGB=2)")
else:
    errors.append("Missing AppIcon-1024.png")

# Check project.yml has no external packages
pyml = (ROOT / "project.yml").read_text()
if re.search(r"^\s*packages:", pyml, re.MULTILINE):
    errors.append("project.yml declares external packages")

print(f"Swift files audited: {len(swift_files)}")
print(f"Total Swift lines:   {total_lines}")
print(f"Routes verified:     {len(routes)}")
print(f"Divisions verified:  {len(div_nums)} (1..68)")
print(f"SwiftData @Models:   {len(models)}")
print(f"Periodic Elements:   {len(el_ids)}")
print(f"Warnings:            {len(warnings)}")
for w in warnings:
    print("  WARN:", w)
print(f"Errors:              {len(errors)}")
for e in errors:
    print("  ERR: ", e)

sys.exit(1 if errors else 0)
