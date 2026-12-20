"""Run the Lua tests with Balatro's LuaJIT DLL, without opening the game."""
import argparse
import ctypes as c
import os
from pathlib import Path

parser = argparse.ArgumentParser()
parser.add_argument("--dll", default=os.getenv("BALATRO_LUA_DLL", "lua51.dll"))
parser.add_argument("--mod", default="mod/BalatroAdvisor")
parser.add_argument("--bench", action="store_true")
options = parser.parse_args()
lib = c.CDLL(str(Path(options.dll).resolve()))
os.chdir(Path(__file__).resolve().parents[1])
p,i,s=c.c_void_p,c.c_int,c.c_char_p
def func(name,ret,*args):
    f=getattr(lib,name)
    f.argtypes=list(args);f.restype=ret
    return f
load=func('luaL_loadbuffer',i,p,s,c.c_size_t,s)
call=func('lua_pcall',i,p,i,i,i)
tostring=func('lua_tolstring',s,p,i,p)
close=func('lua_close',None,p)
def check(name,code,execute=False):
    L=func('luaL_newstate',p)()
    func('luaL_openlibs',None,p)(L)
    try:
        buf=code.encode()
        result=load(L,buf,len(buf),name.encode())
        if not result and execute: result=call(L,0,0,0)
        if result: raise ValueError(tostring(L,-1,None).decode())
    finally:close(L)

mod = Path(options.mod).resolve()
assert (mod / "advisor_engine.lua").is_file()
for file in mod.glob("*.lua"):
    check(file.name, file.read_text(encoding="utf-8-sig"))
tests = [Path("tests/bench_hand.lua")] if options.bench else sorted(Path("tests").glob("test_*.lua"))
for file in tests:
    path = mod / "advisor_engine.lua" if file.name == "test_joker_order.lua" else mod
    prefix = 'arg={[1]=[==[' + path.as_posix() + ']==]}\nos.exit=function(code) assert(code == 0, "test failed") end\n'
    print(file.name, flush=True)
    check(file.name, prefix + file.read_text(encoding="utf-8-sig"), True)
print(f"Passed {len(tests)} files", flush=True)
