"""Modelos detalhados: camadas com ponta ou borda de outra cor. Usa as peças básicas de modelos.py."""
import modelos as M, numpy as np, math, json, sys
from modelos import P, eul, alinhar, eixo, mix, var, un, rng
from PIL import Image
L=[]   # peças do modelo atual
def bloco(g,t,p,cor,rot=None,mat="SmoothPlastic",tr=0.,nome="Forma",forma="Block"): L.append(P(g,forma,t,p,rot,cor,mat,tr,nome))
def elip(g,t,p,cor,rot=None,mat="SmoothPlastic",tr=0.,nome="Forma"): bloco(g,t,p,cor,rot,mat,tr,nome,"Elip")
def tri(g,base,T,N,larg,comp,esp,cor,mat="SmoothPlastic",tr=0.,nome="Pelo"):
    T=un(T);W=un(np.cross(T,N));base=np.array(base,float)
    for s in(1,-1): L.append(P(g,"Wedge",(esp,comp,larg/2),base+T*comp/2+s*W*larg/4,np.column_stack([np.cross(T,-s*W),T,-s*W]),cor,mat,tr,nome))
def mecha(g,base,T,N,larg,comp,esp,cor,ponta=None,mat="SmoothPlastic",tr=0.):
    """Mecha com a ponta de outra cor."""
    base=np.array(base,float);T=un(T);tri(g,base,T,N,larg,comp,esp,cor,mat,tr)
    if ponta is not None: tri(g,base+T*comp*.6+un(N)*esp*.08,T,N,larg*.44,comp*.44,esp*1.08,ponta,mat,tr)
def escama(g,p,T,N,larg,comp,esp,cor,borda,mat="SmoothPlastic",incl=14):
    """Losango com borda: duas peças por escama, inclinada como telha."""
    N=un(N);T=un(np.array(T,float)-N*(np.array(T,float)@N));W=np.cross(T,N)
    R=np.column_stack([W,N,-T])@eul(incl,0,0)@eul(0,45,0);p=np.array(p,float);k=1/math.sqrt(2)
    S=np.array([larg*k,esp,comp*k]);L.append(P(g,"Block",(S[0]*1.2,esp,S[2]*1.2),p-N*esp*.35+T*comp*.05,R,borda,mat,nome="Borda"));L.append(P(g,"Block",(S[0],esp,S[2]),p+N*esp*.25,R,cor,mat,nome="Escama"))
def cobrir(g,c,r,linhas,larg,comp,esp,cor,fluxo,sair=.28,filtro=None,ponta=None,ini=-.85,fim=.92,tr=0.,passo=.74,rot=None,varia=5):
    """Fileiras sobrepostas de mechas sobre uma elipse, de baixo para cima."""
    c=np.array(c,float);r=np.array(r,float);rot=np.eye(3) if rot is None else rot
    for k in range(linhas):
        y=ini+(fim-ini)*k/max(1,linhas-1);rr=math.sqrt(max(0,1-y*y));n=max(4,int(2*math.pi*rr*(r[0]+r[2])/2/(larg*passo)))
        for i in range(n):
            a=2*math.pi*(i+(k%2)/2)/n;d=np.array([math.cos(a)*rr,y,math.sin(a)*rr])
            if filtro and not filtro(d): continue
            nm=un(d/r);f=np.array(fluxo(d) if callable(fluxo) else fluxo,float);t=f-nm*(f@nm)
            if np.linalg.norm(t)<.15: t=np.cross(nm,[1,0,0])
            T=un(un(t)+nm*sair);q=rng.uniform(.88,1.15);kk=k/max(1,linhas-1)
            cc=var(cor(d,kk) if callable(cor) else cor,varia);pp=ponta(d,kk) if callable(ponta) else ponta
            mecha(g,c+rot@(d*r*.96-T*comp*.25),rot@T,rot@nm,larg*q,comp*q,esp,cc,pp,tr=tr)
def fim():
    global L
    r=L[:];L.clear();return r
