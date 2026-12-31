import json,sys,pathlib
p=pathlib.Path(sys.argv[1])/"regno.json"
d=json.loads(p.read_text())
prima=d["giornate_per_stagione"]; d["giornate_per_stagione"]=4
p.write_text(json.dumps(d,ensure_ascii=False,indent=1))
print(f"giornate_per_stagione da {prima} a 4: una stagione nuova ogni quattro giornate")
