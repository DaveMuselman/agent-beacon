#!/usr/bin/env python3
"""Local task-state and activity storage; no screen or input monitoring."""
import argparse, fcntl, json, os, pathlib, subprocess, tempfile, time
STATES = ("working", "thinking", "processing", "waiting", "complete", "stopped", "unknown")
ACTIVE = ("working", "thinking", "processing")
def directory():
    return pathlib.Path.home() / "Library/Application Support/Agent Beacon"
def raw_read():
    try:
        value=json.loads((directory()/"status.json").read_text())
        return value if isinstance(value,dict) else {}
    except (OSError, ValueError): return {}
def read():
    s=raw_read()
    if not s: return {"state":"unknown","message":"No current status","updated":0}
    if s.get("state") in ACTIVE and time.time()-s.get("updated",0)>300:
        return {**s,"state":"unknown","message":"No recent update","needs":"Status stale; check the agent"}
    return s
def set_status(state, message, step=None, needs=None, event=None, reset=False):
    if state not in STATES or not isinstance(message,str) or not message.strip() or len(message)>200: raise ValueError("Invalid state or message")
    for value,limit in [(step,40),(needs,160),(event,180)]:
        if value is not None and (not isinstance(value,str) or len(value)>limit): raise ValueError("Optional text exceeds limit")
    path=directory(); path.mkdir(parents=True,exist_ok=True,mode=0o700)
    with (path/"status.lock").open("a") as lock:
        fcntl.flock(lock,fcntl.LOCK_EX)
        old=raw_read(); history=[] if reset else list(old.get("history",[]))
        if event and (not history or history[-1]!=event): history.append(event)
        value={"state":state,"message":message,"step":step,"needs":needs,"history":history[-20:],"updated":time.time()}
        fd,tmp=tempfile.mkstemp(dir=path)
        try:
            with os.fdopen(fd,"w") as f: json.dump(value,f)
            os.replace(tmp,path/"status.json")
        finally:
            if os.path.exists(tmp): os.unlink(tmp)
    return value
def launch():
    app=pathlib.Path.home()/"Applications/Agent Beacon.app"
    if not app.exists(): raise FileNotFoundError("Run the macOS installer first")
    subprocess.run(["open","-g",str(app)],check=True)
    return {"launched":True}
if __name__=="__main__":
    p=argparse.ArgumentParser()
    p.add_argument("state",choices=(*STATES,"get","launch"))
    p.add_argument("message",nargs="?",default="Ready")
    p.add_argument("--step");p.add_argument("--needs");p.add_argument("--event");p.add_argument("--reset",action="store_true")
    a=p.parse_args()
    print(json.dumps(read() if a.state=="get" else launch() if a.state=="launch" else set_status(a.state,a.message,a.step,a.needs,a.event,a.reset)))
