#!/usr/bin/env python3
"""Minimal local stdio MCP adapter; no HTTP listener or network calls."""
import json, sys
from beacon import read, set_status, launch
TOOLS=[
 {"name":"set_status","description":"Set the visible AI-control state and task description. Call working before controlling the UI and complete or stopped after the last action.","inputSchema":{"type":"object","properties":{"state":{"type":"string","enum":["working","thinking","processing","waiting","complete","stopped","unknown"]},"message":{"type":"string","maxLength":200},"step":{"type":"string","maxLength":40},"needs":{"type":"string","maxLength":160},"event":{"type":"string","maxLength":180},"reset":{"type":"boolean"}},"required":["state","message"],"additionalProperties":False},"annotations":{"readOnlyHint":False,"destructiveHint":False,"idempotentHint":True,"openWorldHint":False}},
 {"name":"get_status","description":"Read the local indicator status, including stale-state detection.","inputSchema":{"type":"object","properties":{},"additionalProperties":False},"annotations":{"readOnlyHint":True,"openWorldHint":False}},
 {"name":"launch_overlay","description":"Open the installed Agent Beacon macOS overlay without taking focus.","inputSchema":{"type":"object","properties":{},"additionalProperties":False},"annotations":{"readOnlyHint":False,"destructiveHint":False,"idempotentHint":True,"openWorldHint":False}}
]
def handle(req):
    method=req.get("method");p=req.get("params") or {}
    if method=="initialize":
        version=p.get("protocolVersion","2025-11-25")
        if version not in ("2024-11-05","2025-03-26","2025-06-18","2025-11-25"):version="2025-11-25"
        return {"protocolVersion":version,"capabilities":{"tools":{}},"serverInfo":{"name":"agent-beacon","version":"0.3.0"}}
    if method=="ping":return {}
    if method=="tools/list":return {"tools":TOOLS}
    if method=="tools/call":
        try:
            name=p["name"];a=p.get("arguments") or {}
            if name=="set_status": result=set_status(**a)
            elif name=="get_status": result=read()
            elif name=="launch_overlay": result=launch()
            else:raise ValueError("Unknown tool")
            return {"content":[{"type":"text","text":json.dumps(result)}]}
        except Exception as e:return {"content":[{"type":"text","text":str(e)}],"isError":True}
    raise NotImplementedError(method)
for line in sys.stdin:
    req={}
    try:
        req=json.loads(line)
        if "id" not in req:continue
        response={"jsonrpc":"2.0","id":req["id"],"result":handle(req)}
    except Exception as e:
        response={"jsonrpc":"2.0","id":req.get("id"),"error":{"code":-32601 if isinstance(e,NotImplementedError) else -32603,"message":str(e)}}
    print(json.dumps(response),flush=True)
