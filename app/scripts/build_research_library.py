#!/usr/bin/env python3
"""Build a bilingual, licensed research corpus; run independently of web deployment."""
import argparse
import hashlib
import json
import re
import time
import urllib.request
import urllib.parse
import xml.etree.ElementTree as ET
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "assets" / "research"
API = "https://www.ebi.ac.uk/europepmc/webservices/rest/"
LICENSE = re.compile(r"^https?://(?:www\.)?creativecommons\.org/licenses/by/[0-9.]+/?$", re.I)
TOPICS = [
    ("Stres akademik", "Academic stress", 'TITLE_ABS:"academic stress"'),
    ("Kecemasan", "Anxiety", 'TITLE_ABS:anxiety'),
    ("Depresi", "Depression", 'TITLE_ABS:depression'),
    ("Tidur", "Sleep", 'TITLE_ABS:sleep'),
    ("Mindfulness", "Mindfulness", 'TITLE_ABS:mindfulness'),
    ("Dukungan sosial", "Social support", 'TITLE_ABS:"social support"'),
    ("Aktivitas fisik", "Physical activity", 'TITLE_ABS:"physical activity"'),
    ("Kesejahteraan mental", "Mental wellbeing", 'TITLE_ABS:wellbeing OR TITLE_ABS:"well-being"'),
    ("Kelelahan akademik", "Academic burnout", 'TITLE_ABS:burnout'),
    ("Ketahanan psikologis", "Psychological resilience", 'TITLE_ABS:resilience'),
]
BASE = '(TITLE_ABS:"university students" OR TITLE_ABS:"college students" OR TITLE_ABS:"medical students") AND OPEN_ACCESS:Y AND HAS_FT:Y AND SRC:MED AND LANG:eng AND NOT PUB_TYPE:"retracted publication" AND NOT PUB_TYPE:"retraction of publication"'
def get(url, limit=12_000_000):
    for attempt in range(3):
        try:
            req=urllib.request.Request(url,headers={"User-Agent":"MentalCareResearchLibrary/2.0"})
            with urllib.request.urlopen(req, timeout=30) as response:
                data=response.read(limit+1)
            if len(data)>limit: raise ValueError("response too large")
            return data
        except Exception:
            if attempt==2: raise
            time.sleep(2**attempt)

def candidates(topic):
    cursor="*"
    visited=set()
    for _ in range(5):
        if cursor in visited: break
        visited.add(cursor)
        url=API+"search?"+urllib.parse.urlencode({"query":f"({BASE}) AND ({topic[2]})","format":"json","resultType":"core","pageSize":150,"cursorMark":cursor})
        response=json.loads(get(url))
        rows=response["resultList"]["result"]
        if not rows: break
        yield from filter_candidates(rows)
        cursor=response.get("nextCursorMark")
        if not cursor: break

def filter_candidates(rows):
    for r in rows:
        pmcid=r.get("pmcid","")
        if not re.fullmatch(r"PMC[0-9]+",pmcid) or r.get("isOpenAccess")!="Y": continue
        if r.get("hasFullTextXML")=="N": continue
        if r.get("isRetracted")=="Y": continue
        if any("retract" in str(x).lower() for x in (r.get("pubTypeList",{}),r.get("commentCorrectionList",{}))): continue
        r["journalTitle"]=r.get("journalTitle") or r.get("journalInfo",{}).get("journal",{}).get("title","")
        if not r.get("title") or not r["journalTitle"]: continue
        yield r

def clean(el):
    return re.sub(r"\s+"," ","".join(el.itertext())).strip() if el is not None else ""
def document(data):
    root=ET.fromstring(data)
    meta=root.find(".//article-meta")
    body=root.find(".//body")
    if meta is None or body is None: raise ValueError("missing full text")
    if root.get("article-type") not in ("research-article","review-article","systematic-review"): raise ValueError("not research/review")
    for rel in root.findall(".//related-article"):
        if any(word in str(rel.attrib).lower() for word in ("retract","expression-of-concern")): raise ValueError("retracted or concern")
    links=[v.strip() for node in meta.findall(".//license") for e in node.iter() for k,v in e.attrib.items() if k.split("}")[-1]=="href" and LICENSE.fullmatch(v.strip())]
    if not links: raise ValueError("no confirmed CC BY license")
    # Keep the article-level copyright and attribution in the source XML.
    title=clean(meta.find("./title-group/article-title"))
    if not title: raise ValueError("title absent")
    blocks=[]
    def add(el,heading=False,translate=True):
        t=clean(el)
        if t: blocks.append({"heading":heading,"text":t,"translate":translate})
    def walk(el):
        tag=el.tag.split("}")[-1]
        if tag in ("title","label"): add(el,True); return
        if tag in ("p","mixed-citation","element-citation"): add(el,False,tag=="p"); return
        if tag=="tr":
            t=" | ".join(clean(x) for x in el)
            if t: blocks.append({"heading":False,"text":t,"translate":True})
            return
        if tag in ("graphic","inline-graphic","media","supplementary-material","alternatives"): return
        for child in el: walk(child)
    abstract=meta.find("./abstract")
    if abstract is not None:
        blocks.append({"heading":True,"text":"Abstract","translate":True}); walk(abstract)
    before=len(blocks);walk(body)
    if len(blocks)==before: raise ValueError("empty body")
    back=root.find("./back")
    if back is not None: walk(back)
    return title,links[0],blocks

def translator():
    import argostranslate.package as pkg
    import argostranslate.translate as tr
    if not any(p.from_code=="en" and p.to_code=="id" for p in pkg.get_installed_packages()):
        pkg.update_package_index()
        model=next(p for p in pkg.get_available_packages() if p.from_code=="en" and p.to_code=="id")
        pkg.install_from_path(model.download())
    def translate(text):
        # Bound input size to reduce neural model truncation. Keep sentence boundaries where possible.
        chunks=[]; current=""
        for word in text.split():
            if current and len(current)+len(word)+1>650:
                chunks.append(current);current=""
            current=(current+" "+word).strip()
        if current: chunks.append(current)
        output=[tr.translate(chunk,"en","id").strip() for chunk in chunks]
        if any(not item for item in output): raise ValueError("empty translation segment")
        return " ".join(output)
    return translate

def atomic(path,obj):
    temp=path.with_suffix(".tmp")
    temp.write_text(json.dumps(obj,ensure_ascii=False,separators=(",",":")),encoding="utf-8")
    temp.replace(path)

def verify_record(row):
    pmcid=row["id"]
    if not re.fullmatch(r"PMC[0-9]+",pmcid): raise ValueError("invalid PMCID")
    data=(ROOT/(pmcid+".xml")).read_bytes()
    title,license,blocks=document(data)
    t=json.loads((ROOT/(pmcid+".id.json")).read_text(encoding="utf-8"))
    if t.get("sourceSha256")!=hashlib.sha256(data).hexdigest(): raise ValueError("source hash differs")
    if title!=row["title"] or license!=row["license"] or t["title"]!=row["titleId"] or not t["title"].strip(): raise ValueError("metadata mismatch")
    if len(t["blocks"])!=len(blocks): raise ValueError("missing translated blocks")
    for src,dst in zip(blocks,t["blocks"],strict=True):
        if src["heading"]!=dst["heading"] or not dst["text"].strip(): raise ValueError("block mismatch")
        if not src["translate"] and src["text"]!=dst["text"]: raise ValueError("citation altered")
    return True

def verify_catalog(target):
    rows=json.loads((ROOT/"catalog.json").read_text(encoding="utf-8"))
    if len(rows)<target or len({r["id"] for r in rows})!=len(rows): raise ValueError("target not met or duplicate IDs")
    for row in rows: verify_record(row)
    print(f"Verified {len(rows)} distinct bilingual full-text articles")
    return rows

def main():
    parser=argparse.ArgumentParser()
    parser.add_argument("--target",type=int,default=120)
    parser.add_argument("--verify-only",action="store_true")
    parser.add_argument("--shard-index",type=int,default=0)
    parser.add_argument("--shard-count",type=int,default=1)
    parser.add_argument("--output",type=Path,default=None)
    args=parser.parse_args()
    global ROOT
    if not 1<=args.target<=250: parser.error("invalid target")
    if not 1<=args.shard_count<=16 or not 0<=args.shard_index<args.shard_count: parser.error("invalid shard")
    if args.output is not None: ROOT=args.output.resolve()
    ROOT.mkdir(parents=True,exist_ok=True)
    if args.verify_only:
        verify_catalog(args.target)
        return
    translate=translator()
    rows=[]; seen=set(); catalog=ROOT/"catalog.json"
    if catalog.exists():
        for r in json.loads(catalog.read_text(encoding="utf-8")):
            try:
                if r["id"] not in seen and int(r["id"][3:])%args.shard_count==args.shard_index and verify_record(r):
                    rows.append(r);seen.add(r["id"])
            except Exception as exc:
                print(f"Rebuilding incomplete record: {exc}")
    # Round robin to avoid a catalog dominated by one topic.
    sources=[(topic,iter(candidates(topic))) for topic in TOPICS]
    while len(rows)<args.target and sources:
        active=[]
        for topic,source in sources:
            if len(rows)>=args.target: break
            while True:
                try: r=next(source)
                except StopIteration: break
                except Exception as exc: print(f"Search unavailable {topic[0]}: {exc}");break
                pmcid=r["pmcid"]
                if pmcid in seen or int(pmcid[3:])%args.shard_count!=args.shard_index: continue
                seen.add(pmcid)
                try:
                    data=get(API+pmcid+"/fullTextXML")
                    title,license,blocks=document(data)
                    translated=[]
                    for b in blocks:
                        t=b["text"]
                        # Bibliographic citations remain in the publication language.
                        value=translate(t).strip() if b["translate"] else t
                        if not value: raise ValueError("empty translation")
                        translated.append({"heading":b["heading"],"text":value})
                    title_id=translate(title).strip()
                    if not title_id: raise ValueError("empty translated title")
                    row={"id":pmcid,"title":title,"titleId":title_id,"journal":r["journalTitle"],"year":str(r.get("pubYear","")),"topicId":topic[0],"topicEn":topic[1],"authors":r.get("authorString",""),"license":license}
                    (ROOT/(pmcid+".xml")).write_bytes(data)
                    atomic(ROOT/(pmcid+".id.json"),{"title":title_id,"engine":"Argos Translate en-id","sourceSha256":hashlib.sha256(data).hexdigest(),"blocks":translated})
                    verify_record(row)
                    rows.append(row)
                    atomic(catalog,rows)
                    print(f"Prepared {pmcid} ({len(rows)})",flush=True)
                    active.append((topic,source))
                    time.sleep(.25)
                    break
                except Exception as exc:
                    print(f"Skipped {pmcid}: {exc}",flush=True)
        sources=active
    if len(rows)<args.target:
        raise SystemExit(f"Only {len(rows)} complete licensed bilingual records; target {args.target} not met.")
    verify_catalog(args.target)
    print("Bilingual corpus verified for completeness; translation is machine-generated, not clinically reviewed.")
if __name__=="__main__": main()
