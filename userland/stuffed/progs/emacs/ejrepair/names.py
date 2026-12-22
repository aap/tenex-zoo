import sys,re; sys.path.insert(0, __import__('os').path.dirname(__import__('os').path.abspath(__file__)))
from vit2 import chain
from collections import Counter
def libnames(path):
    out=open(path,'rb').read()
    s,w,starts,end,L0,q0,qn=chain(out)
    c=Counter(x - st for x in w[q0+1:q0+qn] for st in starts); off=c.most_common(1)[0][0]
    names=[]
    for i in range(q0+1,q0+qn,2):
        st=w[i]-off; L=s[st+1]|s[st+2]<<7|s[st+3]<<14
        names.append(s[st+4:st+L].decode('latin1'))
    return names, s
if __name__=='__main__':
    names,s=libnames(sys.argv[1])
    print(len(names)); print(names)

def libdefs(path):
    out=open(path,'rb').read()
    s,w,starts,end,L0,q0,qn=chain(out)
    c=Counter(x - st for x in w[q0+1:q0+qn] for st in starts); off=c.most_common(1)[0][0]
    d={}
    for i in range(q0+1,q0+qn,2):
        st=w[i]-off; L=s[st+1]|s[st+2]<<7|s[st+3]<<14
        v=w[i+1]-off; LV=s[v+1]|s[v+2]<<7|s[v+3]<<14
        d[s[st+4:st+L].decode('latin1')]=s[v+4:v+LV].decode('latin1')
    return d
