# -*- coding: utf-8 -*-
# NAHID Protected Runtime Loader — source is encrypted; nothing readable on disk
import sys, os, base64, hashlib, zlib, importlib.abc, importlib.util
from pathlib import Path

_BASE = Path(__file__).resolve().parent
_SECRET = b"NAHID-H4CKS-TCP-BOT-PROTECT-v1-2026!!"
_KEY = hashlib.sha256(_SECRET).digest()

def _dec(b85: str) -> bytes:
    from Crypto.Cipher import AES
    from Crypto.Util.Padding import unpad
    raw = base64.b85decode(b85.encode("ascii"))
    iv, ct = raw[:16], raw[16:]
    pt = AES.new(_KEY, AES.MODE_CBC, iv).decrypt(ct)
    return zlib.decompress(unpad(pt, 16))

from _nahid_data import BLOBS

_PLAIN = {}
for _k, _v in BLOBS.items():
    _PLAIN[_k] = _dec(_v)

class _NahidLoader(importlib.abc.MetaPathFinder, importlib.abc.Loader):
    def __init__(self):
        self._modmap = {}
        for path, data in _PLAIN.items():
            if not path.endswith(".py"):
                continue
            rel = path[:-3].replace("\\", "/").replace("/", ".")
            self._modmap[rel] = data.decode("utf-8", "replace")

    def find_spec(self, fullname, path, target=None):
        if fullname in self._modmap:
            is_pkg = (fullname + ".__init__") in self._modmap or any(
                k.startswith(fullname + ".") for k in self._modmap
            )
            # only mark package if it has submodules or __init__
            has_init = (fullname + ".__init__") in self._modmap
            has_sub = any(k.startswith(fullname + ".") for k in self._modmap)
            return importlib.util.spec_from_loader(fullname, self, is_package=(has_init or has_sub and fullname.count(".") == 0 and fullname == "Pb2"))
        has_init = (fullname + ".__init__") in self._modmap
        has_sub = any(k.startswith(fullname + ".") for k in self._modmap)
        if has_init or has_sub:
            return importlib.util.spec_from_loader(fullname, self, is_package=True)
        return None

    def create_module(self, spec):
        return None

    def exec_module(self, module):
        name = module.__name__
        src = None
        if name in self._modmap:
            src = self._modmap[name]
        elif name + ".__init__" in self._modmap:
            src = self._modmap[name + ".__init__"]
        if src is None:
            # empty package shell
            module.__path__ = [str(_BASE)]
            module.__package__ = name
            module.__file__ = f"<nahid:{name}>"
            return
        module.__file__ = f"<nahid:{name}>"
        if name == "Pb2" or (name + ".__init__") in self._modmap or any(k.startswith(name + ".") for k in self._modmap):
            module.__path__ = [str(_BASE)]
            module.__package__ = name
        else:
            module.__package__ = name.rpartition(".")[0] or None
        code = compile(src, module.__file__, "exec")
        exec(code, module.__dict__)

_loader = _NahidLoader()
sys.meta_path.insert(0, _loader)

def get_asset(name: str) -> bytes:
    if name in _PLAIN:
        return _PLAIN[name]
    raise FileNotFoundError(name)

def main():
    os.chdir(_BASE)
    from pathlib import Path as _P
    _orig_read_text = _P.read_text
    def _patched_read_text(self, *a, **kw):
        try:
            if self.name == "panel.html" or str(self).endswith("panel.html"):
                return get_asset("panel.html").decode("utf-8")
        except Exception:
            pass
        return _orig_read_text(self, *a, **kw)
    _P.read_text = _patched_read_text

    import builtins, io
    _orig_open = builtins.open
    def _patched_open(file, mode="r", *a, **kw):
        try:
            s = str(file)
            if s.endswith("panel.html"):
                data = get_asset("panel.html")
                if "b" in mode:
                    return io.BytesIO(data)
                return io.StringIO(data.decode("utf-8"))
        except Exception:
            pass
        return _orig_open(file, mode, *a, **kw)
    builtins.open = _patched_open

    src = _loader._modmap.get("main")
    if not src:
        print("main module missing in payload")
        sys.exit(1)
    code = compile(src, "<nahid:main>", "exec")
    g = {"__name__": "__main__", "__file__": "<nahid:main>", "__package__": None}
    exec(code, g)

if __name__ == "__main__":
    main()
