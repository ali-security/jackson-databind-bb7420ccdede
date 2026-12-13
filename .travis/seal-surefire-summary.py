#!/usr/bin/env python3
"""Print every skipped test with its reason, then a TOTAL line, from surefire XML reports.

Exits 1 when any test failed or errored so the Travis leg goes red.
"""
import glob
import os
import sys
import xml.etree.ElementTree as ET

report_dir = sys.argv[1] if len(sys.argv) > 1 else "target/surefire-reports"
files = sorted(glob.glob(os.path.join(report_dir, "TEST-*.xml")))
total = failures = errors = skipped = 0
skip_lines = []
for path in files:
    root = ET.parse(path).getroot()
    for case in root.iter("testcase"):
        total += 1
        name = "%s.%s" % (case.get("classname"), case.get("name"))
        if case.find("failure") is not None:
            failures += 1
            print("FAILED: %s" % name)
        elif case.find("error") is not None:
            errors += 1
            print("ERROR: %s" % name)
        else:
            skip = case.find("skipped")
            if skip is not None:
                skipped += 1
                reason = skip.get("message") or "no reason given (@Ignore)"
                skip_lines.append("SKIPPED: %s -- %s" % (name, reason))

print("Surefire report files: %d" % len(files))
for line in skip_lines:
    print(line)
passed = total - failures - errors - skipped
print(
    "TOTAL: Tests run: %d, Passed: %d, Failures: %d, Errors: %d, Skipped: %d"
    % (total, passed, failures, errors, skipped)
)
sys.exit(1 if (failures or errors or total == 0) else 0)
