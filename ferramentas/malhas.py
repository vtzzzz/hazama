"""Gera src/malhas a partir dos modelos. Uso: python3 malhas.py [koda iron kira tenryu varinha efeitos]"""
import sys,numpy as np,math
import detalhe as D, caes, escultor as ES
from modelos import P
MECHAS=[]
_tri=D.tri
def tri(g,base,T,N,larg,comp,esp,cor,mat="SmoothPlastic",tr=0.,nome="Pelo"):
    """Mesma chamada de sempre, mas anota a mecha para a malha."""
    n=len(D.L);_tri(g,base,T,N,larg,comp,esp,cor,mat,tr,nome)
    if nome in("Pelo",) and tr<.9:
        for p in D.L[n:]: p.mecha=True;p.vez=len(MECHAS)
        MECHAS.append(dict(g=g,base=np.array(base,float),T=T,N=N,larg=larg,comp=comp,esp=esp,cor=cor,mat=mat))
def mecha(g,base,T,N,larg,comp,esp,cor,ponta=None,mat="SmoothPlastic",tr=0.):
    n=len(D.L);a=len(MECHAS);_mecha(g,base,T,N,larg,comp,esp,cor,ponta,mat,tr);del MECHAS[a:]
    for p in D.L[n:]: p.mecha=True;p.vez=len(MECHAS)
    MECHAS.append(dict(g=g,base=np.array(base,float),T=T,N=N,larg=larg*1.12,comp=comp*1.06,esp=esp,cor=cor,ponta=ponta,mat=mat,fios=1 if larg>1.3 and comp>1.9 and g=='Cabeca' else None))
_mecha=D.mecha
def ligar(*mods):
    D.tri=tri;D.mecha=mecha
    for m in mods:
        for n,f in(("tri",tri),("mecha",mecha)):
            if hasattr(m,n): setattr(m,n,f)
def linhas(r,base=(0,0,0),pivos=None,R=None):
    """Entrega as malhas no formato do simulador."""
    o=[]
    for n,(V,F,C,mat) in r.items():
        g=n.split('_')[0];o.append((V+np.array(pivos[g] if pivos else (0,0,0)),F,C,mat))
    return o
GIRA=np.diag([-1.,1,-1])
def fazer(quais):
    import kira,tenryu,formas,leao;ligar(caes,kira,tenryu,leao);r={}
    for n in quais:
        MECHAS.clear()
        if n=='varinha': m=formas.varinha()
        elif n=='efeitos': m=formas.tudo()
        elif n=='leao':
            ps=leao.leao();m=ES.esculpir(ps,MECHAS,{'Cima':(0,0,0),'Mandibula':(0,0,0),'Juba':(0,0,0)},alvo={'Cima':4200,'Mandibula':1600},fios=1,semfusao=('Olho','Garganta'))
        elif n=='tenryu':
            ps=tenryu.construir();gs=sorted({p.g for p in ps});m=ES.esculpir(ps,MECHAS,{g:(0,0,0) for g in gs},alvo={g:(3600 if g=='Cabeca' else 110) for g in gs},fios=1,passo=.24)
        else:
            if n=='iron': ps,pv=caes.iron()
            elif n=='koda': ps,pv=caes.koda(),caes.PK
            else: ps,pv=kira.kira(),kira.PR
            m=ES.esculpir(ps,MECHAS,pv,fora=('Comporta','Coracao') if n=='iron' else ())
        nome={'koda':'Koda','iron':'Iron','kira':'Kira','tenryu':'Tenryu','varinha':'Varinha','efeitos':'Efeitos','leao':'Leao'}[n];r[n]=m;print(n,'malhas',len(m),'triângulos',ES.gravar(nome,m))
    return r
if __name__=='__main__': fazer(sys.argv[1:] or ['koda','iron','kira','tenryu','varinha','efeitos','leao'])
