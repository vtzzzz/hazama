"""Gera src/regioes/mundo e src/regioes/dados. Uso: python3 gerar.py [regiao...]"""
import json
from lugares import *
from scipy.ndimage import distance_transform_edt
import modelos as M
RZ=os.path.dirname(os.path.dirname(AQ));SEMTOQUE={'Folha','Luz','Traco','Coral','Boneco'}
# Centro de cada região no lugar. Múltiplo de 4 mais 2, para casar com a grade do terreno.
ONDE=dict(aokiri=(2,2),shizume=(1202,2),mizukage=(2402,2),raiko=(2,1202),kurai=(1202,1202),hikari=(2402,1202))
AB=''.join(chr(c) for c in range(40,127) if chr(c)!='\\')   # 86 símbolos
def terreno(s):
    d=distance_transform_edt(~s.fora);lo=float(s.H[~s.fora].min());fundo=lo-7-34*np.sqrt(np.clip(d/d.max(),0,1))-ruido(77,2)*3
    q=lambda v:int(np.clip(round((v+80)*20),0,len(AB)**2-1));c=lambda v:AB[q(v)//len(AB)]+AB[q(v)%len(AB)]
    return [''.join('.....' if s.fora[i,j] else c(s.H[i,j])+AB[s.M[i,j]]+c(fundo[i,j]) for j in range(N)) for i in range(N)]
for n in sys.argv[1:] or TODAS:
    s,ceu=TODAS[n]();ox,oz=ONDE[n];gs={}
    for p in s.L:
        p.pos=p.pos+np.array([ox,0,oz]);ex={"CastShadow":bool(p.tr<.05 and max(p.tam)>3.2 and p.mat!='Neon')}
        if p.nome in SEMTOQUE: ex.update(CanCollide=False,CanTouch=False,CanQuery=False)
        i=M.item(p,ex);i["Properties"]["CFrame"]["CFrame"]["position"]=[round(float(v),2) for v in p.pos];i["Properties"]["Size"]=[max(.05,round(float(v),2)) for v in p.tam]
        if not i["Children"]: del i["Children"]
        gs.setdefault(p.g,[]).append(i)
    lz=[{"Name":"Lume","ClassName":"Part","Properties":{"Anchored":True,"CanCollide":False,"CanTouch":False,"CanQuery":False,"CastShadow":False,"Transparency":1,"Size":[.4,.4,.4],"Position":[round(p[0]+ox,2),round(p[1],2),round(p[2]+oz,2)]},"Children":[{"Name":"Luz","ClassName":"PointLight","Properties":{"Color":[c/255 for c in cor],"Range":min(60,al),"Brightness":round(fo*1.3,2),"Shadows":False}}]} for g,p,cor,al,fo in s.luzes]
    json.dump({"ClassName":"Model","Children":[{"Name":g,"ClassName":"Model","Children":f} for g,f in gs.items()]+[{"Name":"Luzes","ClassName":"Model","Children":lz}]},open(f'{RZ}/src/regioes/mundo/{s.nome}.model.json','w'),separators=(',',':'),ensure_ascii=False)
    zc=192
    while any(s.fora[int((zc+f+MEIO)/4),int(MEIO/4)+e] for f in(-8,0,8) for e in(-2,0,2)): zc-=4
    ci=s.h(0,zc);linhas=terreno(s);agua='nil' if s.agua is None else repr(float(s.agua))
    open(f'{RZ}/src/regioes/dados/{s.nome}.luau','w').write('-- Gerado por ferramentas/regioes/gerar.py. Não editar à mão.\nreturn {\n\tcentro = Vector3.new(%d, 0, %d),\n\tchegada = Vector3.new(%d, %.1f, %d),\n\tagua = %s :: number?,\n\tlinhas = {\n%s\n\t},\n}\n'%(ox,oz,ox,ci+4,oz+zc,agua,'\n'.join("\t\t'"+l.replace("'","\\'")+"'," for l in linhas)))
    print(s.nome,len(s.L),'peças, chão na chegada',round(ci,1),'z',zc)
