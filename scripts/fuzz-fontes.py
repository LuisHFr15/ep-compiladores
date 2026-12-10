#!/usr/bin/env python3
# Fuzz diferencial: roda cada fonte no cobc e no MARS com entradas aleatorias (digitos, decimais, texto, vazio)
# e confere que a saida de um e prefixo da do outro (o MARS encerra no fim da entrada; o cobc pode continuar em laco).
# Uso: scripts/fuzz-fontes.py <n-entradas-por-programa> PROGRAMA...
import os, random, subprocess, sys, shutil, tempfile, concurrent.futures as cf
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC=ROOT+'/inputs/codigo_fonte_cobol'
MARS=ROOT+'/tools/mars/Mars4_5.jar'
POOL=['0','1','2','3','5','7','10','15','99','100','101','102','103','12345','0,5','1,50','10,25','10.5','3.14','-3','+7','  8','9999999999','abc','ABC','S','N','s','n','','  ','X','1','2','/','+','-','*','12abc','1,2,3','00000','50,00','7,25','4','6','8','9','CPF','11222333000181','52998224725','529.982.247-25']
def sh(cmd, inp, cwd, tmo):
    try:
        p=subprocess.run(cmd,input=inp,cwd=cwd,capture_output=True,timeout=tmo)
        return p.stdout[:300000], p.returncode, p.stderr
    except subprocess.TimeoutExpired as e:
        return (e.stdout or b'')[:300000], 124, b''
def deps(name):
    seen=[name]; q=[name]
    import re
    while q:
        n=q.pop()
        for ext in ('cbl','cob'):
            f=f'{SRC}/{n}.{ext}'
            if os.path.exists(f):
                t=open(f,encoding='utf-8',errors='replace').read()
                for c in re.findall(r"CALL\s+['\"]([A-Za-z0-9_-]+)['\"]",t,re.I):
                    c=c.upper()
                    if c not in seen and (os.path.exists(f'{SRC}/{c}.cbl') or os.path.exists(f'{SRC}/{c}.cob')):
                        seen.append(c); q.append(c)
    return seen
COBOLC='/tmp/cobolc'

def one(name, n, seed):
    rnd=random.Random(seed)
    tmp=tempfile.mkdtemp(prefix='fz_'+name+'_')
    srcs=[]
    for d in deps(name):
        for ext in ('cbl','cob'):
            f=f'{SRC}/{d}.{ext}'
            if os.path.exists(f): srcs.append(f)
    # first is main
    main=[s for s in srcs if os.path.basename(s).split('.')[0]==name][0]
    srcs=[main]+[s for s in srcs if s!=main]
    r=subprocess.run(['cobc','-x','-I',SRC,'-o',tmp+'/ref.bin']+srcs,capture_output=True)
    if r.returncode: return name,'sem-ref',[]
    r=subprocess.run([COBOLC,'-I',SRC,'-asm',tmp+'/p.asm',main],capture_output=True)
    if r.returncode: return name,'nao-compila',[]
    bad=[]
    for k in range(n):
        lines=[rnd.choice(POOL) for _ in range(rnd.randint(2,10))]
        inp=('\n'.join(lines)+'\n').encode('latin-1')
        outs=[]
        for side in ('ref','mars'):
            w=tmp+'/'+side+str(k); os.makedirs(w)
            for dd in (ROOT+'/tests/smoke/'+name+'.data', ROOT+'/tests/data/'+name):
                if os.path.isdir(dd):
                    for f in os.listdir(dd): shutil.copy(dd+'/'+f, w)
        ref,rc,_=sh([tmp+'/ref.bin'],inp,tmp+'/ref'+str(k),8)
        mars,mc,merr=sh(['java','-Dfile.encoding=ISO-8859-1','-Dstdout.encoding=ISO-8859-1','-jar',MARS,'nc','me','sm',tmp+'/p.asm'],inp,tmp+'/mars'+str(k),60)
        a=ref; b=mars
        ok = a.startswith(b) or b.startswith(a)
        if (b'Exception' in merr and b'readString' not in merr) or b'Error in' in merr:
            bad.append((lines, '', 'MARS: '+merr.decode('latin-1')[:200], rc, mc))
            continue
        if not ok:
            i=0
            while i<min(len(a),len(b)) and a[i]==b[i]: i+=1
            bad.append((lines, a[max(0,i-60):i+60].decode('latin-1'), b[max(0,i-60):i+60].decode('latin-1'), rc, mc))
    shutil.rmtree(tmp,ignore_errors=True)
    return name,'ok',bad
if __name__=='__main__':
    names=sys.argv[2:]; n=int(sys.argv[1])
    COBOLC=tempfile.mkdtemp(prefix='fzbin_')+'/cobolc'
    subprocess.run(['go','build','-o',COBOLC,'./cmd/cobolc'],cwd=ROOT,check=True)
    with cf.ThreadPoolExecutor(3) as ex:
        futs=[ex.submit(one,nm,n,hash(nm)&0xffff) for nm in names]
        for f in futs:
            name,st,bad=f.result()
            print(f'## {name}: {st} divergencias={len(bad)}')
            for lines,a,b,rc,mc in bad[:2]:
                print('   entrada:',lines)
                print('   cobc  :',repr(a))
                print('   mars  :',repr(b))
