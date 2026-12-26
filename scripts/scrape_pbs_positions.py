# -*- coding: utf-8 -*-
"""从 PBS 源系统抓取职位管理全量列表数据（可复现脚本）。"""
import concurrent.futures
import html
import json
import re
import sys
import urllib.request

BASE = "http://192.168.249.144:8018/pbsbpm/organization/position.do"
COOKIE_FILE = "C:/Users/lii10/AppData/Local/Temp/pbs.cookie"
COOKIE = open(COOKIE_FILE, encoding="utf-8").read().strip().splitlines()[-1]
# 从 Netscape cookie 文件提取 JSESSIONID
jsession = None
for line in open(COOKIE_FILE, encoding="utf-8"):
    if line.startswith("#") or not line.strip():
        continue
    parts = line.split("\t")
    if len(parts) >= 7 and parts[5] == "JSESSIONID":
        jsession = parts[6].strip()
        break
if not jsession:
    m = re.search(r"JSESSIONID=([^;\s]+)", COOKIE)
    jsession = m.group(1) if m else None
if not jsession:
    raise RuntimeError("未找到 JSESSIONID，请先登录源系统")

HEADERS = {"Cookie": "JSESSIONID=" + jsession}
ROW_RE = re.compile(r'<tr class="(?:odd|even)">(.*?)</tr>', re.S)
TD_RE = re.compile(r"<td[^>]*>(.*?)</td>", re.S)
TAG_RE = re.compile(r"<[^>]+>")


def clean(s):
    return html.unescape(TAG_RE.sub("", s)).strip()


def fetch_page(page):
    url = BASE + ("?page=%d" % page if page > 1 else "")
    req = urllib.request.Request(url, headers=HEADERS)
    with urllib.request.urlopen(req, timeout=30) as resp:
        body = resp.read().decode("utf-8", errors="replace")
    rows = []
    for m in ROW_RE.finditer(body):
        tds = [clean(x) for x in TD_RE.findall(m.group(1))]
        if len(tds) < 8:
            continue
        idm = re.search(r'<input[^>]*value="(\d+)"[^>]*name="delId"', m.group(1)) or re.search(r'<input[^>]*name="delId"[^>]*value="(\d+)"', m.group(1))
        posid = idm.group(1) if idm else ""
        if not posid:
            continue
        rows.append({
            "posid": posid,
            "posname": tds[1],
            "pposname": tds[2],
            "deptname": tds[3],
            "compname": tds[4],
            "usersname": tds[5],
            "isVirtual": "1" if tds[6] == "是" else "0",
        })
    return page, rows


def main():
    total_pages = 148
    all_rows = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
        futs = {ex.submit(fetch_page, p): p for p in range(1, total_pages + 1)}
        for i, fut in enumerate(concurrent.futures.as_completed(futs), 1):
            p = futs[fut]
            try:
                _, rows = fut.result()
                all_rows.extend(rows)
            except Exception as e:
                print("PAGE_FAIL", p, e, file=sys.stderr)
            if i % 30 == 0:
                print("fetched", i, "pages, rows", len(all_rows), file=sys.stderr)
    all_rows.sort(key=lambda r: int(r["posid"]), reverse=True)
    seen = set()
    uniq = []
    for r in all_rows:
        if r["posid"] not in seen:
            seen.add(r["posid"])
            uniq.append(r)
    with open("C:/Users/lii10/AppData/Local/Temp/pbs_positions.json", "w", encoding="utf-8") as f:
        json.dump(uniq, f, ensure_ascii=False, indent=2)
    print("TOTAL", len(uniq), "UNIQUE", len(uniq), file=sys.stderr)


if __name__ == "__main__":
    main()
