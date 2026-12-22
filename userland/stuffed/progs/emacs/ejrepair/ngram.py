import math
from collections import defaultdict
N = 5
class NG:
    def __init__(self, paths):
        self.c = [defaultdict(int) for _ in range(N + 1)]   # c[k][(ctx..., ch)]
        self.t = [defaultdict(int) for _ in range(N + 1)]   # t[k][ctx]
        self.u = [defaultdict(set) for _ in range(N + 1)]
        for p in paths:
            t = bytes(x & 127 for x in open(p, 'rb').read())
            for i in range(len(t)):
                for k in range(N):
                    if i - k < 0: break
                    ctx = t[i-k:i]
                    self.c[k][ctx + t[i:i+1]] += 1; self.t[k][ctx] += 1
                    self.u[k][ctx].add(t[i])
        self.cache = {}
    def cost(self, ctx, ch):
        key = (ctx, ch)
        r = self.cache.get(key)
        if r is not None: return r
        p = 1.0 / 128
        for k in range(0, min(len(ctx), N - 1) + 1):
            cx = ctx[len(ctx)-k:] if k else b''
            tot = self.t[k].get(cx, 0)
            if not tot: break
            u = len(self.u[k][cx])
            lam = tot / (tot + u)        # Witten-Bell
            p = lam * self.c[k].get(cx + bytes([ch]), 0) / tot + (1 - lam) * p
        r = -math.log(p)
        self.cache[key] = r
        return r
