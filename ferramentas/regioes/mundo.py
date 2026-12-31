"""O mundo inteiro num lugar só: onde fica cada região, as pontes, o terreno e o mapa.
   python3 mundo.py            gera tudo
   python3 mundo.py peso       só mostra quantas peças cada região tem"""
import json
from ermos import *
from scipy.ndimage import distance_transform_edt
import modelos as M
RZ=os.path.dirname(os.path.dirname(AQ));SEMTOQUE={'Folha','Luz','Traco','Coral','Boneco'}
# Centro (múltiplo de 4 mais 2, para casar com a grade do terreno) e giro. O sul de cada região, por onde se chega, olha para o Santuário da Origem.
ONDE=dict(aokiri=((2,922),0),shizume=((-794,462),90),mizukage=((-794,-458),90),kurai=((2,-918),0),raiko=((798,-458),-90),hikari=((798,462),-90),origem=((2,2),0),provaKoda=((2,1454),0),provaKira=((-478,1166),0),provaIron=((482,1166),0))
# Vizinhas ligadas por ponte, na volta do mundo.
VOLTA=['aokiri','shizume','mizukage','kurai','raiko','hikari']
PROVAS=dict(provaKira=0,provaIron=180,provaKoda=270)
SELO=dict(aokiri=90,shizume=150,mizukage=210,kurai=270,raiko=330,hikari=30)
PONTOS=dict(
 aokiri=[("Casa da Convergência",-72,-30),("Campo de Treino",-122,38),("Bosque do Sopro",92,-118),("Feira das Varinhas",29,106),("Oficina da Mestra Sayo",-8,62),("Mosteiro Submerso",112,66)],
 shizume=[("Clareira de Iwane",104,32),("Templo Engolido",0,-128),("Copa do Povo",0,30),("Lago de Renju",62,-72),("Cura dos Nemori",-26,136)],
 mizukage=[("Aldeia da Maré",-86,72),("Portal do Mar",0,-46),("Registros de Minazoko",0,-132),("Âncora de Kaishin",78,-108),("Frota Afundada",-116,-140),("Estaleiro",112,106)],
 raiko=[("Santuário de Hatagami",0,-130),("Montanha Rachada",126,-66),("Minas Eletrificadas",74,-4),("A Primeira Varinha",66,116),("Forjas dos Talha-Raios",-58,34)],
 kurai=[("Fortaleza dos Clãs",0,-118),("Clãs Livres",-94,86),("Aldeia Queimada",-134,-74),("Câmara da Essência",128,-106),("Trono Vazio",120,-20),("Casa dos Kagemori",86,48),("Catacumbas",100,150)],
 hikari=[("Grande Observatório",0,-134),("Prova do Primeiro Brilho",128,14),("Arquivo Selado",114,-84),("Santuário do Primeiro Brilho",-112,-92),("Praça do Astrolábio",0,36)],
 origem=[("Santuário da Origem",0,0)],provaKoda=[],provaKira=[],provaIron=[])
ANEIS=dict(hikari=dict(GrandeObservatorio=(0,77,-134,.05),PracaDoAstrolabio=(0,23,36,.35),PrimeiroBrilho=(-112,43,-92,.35)),kurai=dict(CamaraDaEssencia=(128,None,-106,.3)))
AB=''.join(chr(c) for c in range(40,127) if chr(c)!='\\')   # 86 símbolos
def giro(n): return eul(0,ONDE[n][1],0)
def mundo(n,x,z,y=0): (ox,oz),_=ONDE[n];v=giro(n)@np.array([x,y,z],float);return np.array([v[0]+ox,y,v[2]+oz])
def rumo(n,m):
    """Ângulo, no desenho da região n, para onde fica o lugar m."""
    (a,_),(b,_)=ONDE[n],ONDE[m];v=giro(n).T@np.array([b[0]-a[0],0,b[1]-a[1]],float);return round(math.degrees(math.atan2(v[2],v[0])))
def portas(n):
    i=VOLTA.index(n);return [rumo(n,m) for m in ['origem',VOLTA[i-1],VOLTA[(i+1)%6],*(PROVAS if n=='aokiri' else ())]]
def girar(A,g):
    """Gira a grade junto com a região. W[z',x'] recebe H[z,x]."""
    return {0:A,90:A.T[::-1],-90:A.T[:,::-1],180:A[::-1,::-1]}[g]
def terreno(s,g):
    d=distance_transform_edt(~s.fora);lo=float(s.H[~s.fora].min());fundo=np.minimum(lo-7,-4)-34*np.sqrt(np.clip(d/d.max(),0,1))-ruido(77,2,s.n)*3
    H,Mt,F,B=[girar(v,g) for v in(s.H,s.M,s.fora,fundo)];q=lambda v:int(np.clip(round((v+80)*20),0,len(AB)**2-1));c=lambda v:AB[q(v)//len(AB)]+AB[q(v)%len(AB)]
    return ['' if F[i].all() else ''.join('.....' if F[i,j] else c(H[i,j])+AB[Mt[i,j]]+c(B[i,j]) for j in range(s.n)) for i in range(s.n)]
def item(p,ex=None):
    e={"CastShadow":bool(p.tr<.05 and max(p.tam)>3.2 and p.mat!='Neon')}
    if p.nome in SEMTOQUE: e.update(CanCollide=False,CanTouch=False,CanQuery=False)
    i=M.item(p,{**e,**(ex or {})});c=i["Properties"]["CFrame"]["CFrame"];c["position"]=[round(float(v),2) for v in p.pos];c["orientation"]=[[round(float(v),4) for v in l] for l in p.rot];i["Properties"]["Size"]=[max(.05,round(float(v),2)) for v in p.tam]
    if not i["Children"]: del i["Children"]
    return i
def lume(p,cor,al,fo): return {"Name":"Lume","ClassName":"Part","Properties":{"Anchored":True,"CanCollide":False,"CanTouch":False,"CanQuery":False,"CastShadow":False,"Transparency":1,"Size":[.4,.4,.4],"Position":[round(float(v),2) for v in p]},"Children":[{"Name":"Luz","ClassName":"PointLight","Properties":{"Color":[c/255 for c in cor],"Range":min(60,al),"Brightness":round(fo*1.3,2),"Shadows":False}}]}
def modelo(pecas,luzes,nome):
    """Grande fica sempre à vista; Detalhe some, em cada cliente, quando a região está longe."""
    gs={'Grande':{},'Detalhe':{}}
    for p in pecas: gs['Grande' if max(p.tam)>=9 or p.nome in('Anel','Cupula','Telhado') else 'Detalhe'].setdefault(p.g,[]).append(item(p))
    f=lambda t:[{"Name":g,"ClassName":"Model","Children":v} for g,v in gs[t].items()]
    json.dump({"ClassName":"Folder","Children":[{"Name":"Grande","ClassName":"Folder","Children":f('Grande')},{"Name":"Detalhe","ClassName":"Folder","Children":f('Detalhe')+[{"Name":"Luzes","ClassName":"Model","Children":luzes}]}]},open(f'{RZ}/src/mundo/regioes/{nome}.model.json','w'),separators=(',',':'),ensure_ascii=False)
def borda(s,de,ate,folga=9):
    """Último chão firme andando de um ponto a outro."""
    de,ate=np.array(de,float),np.array(ate,float);L=np.linalg.norm(ate-de);u=(ate-de)/L;ult=de
    for t in np.arange(0,L,2.):
        q=de+u*(t+folga);i,j=int(round((q[1]+s.meio)/4)),int(round((q[0]+s.meio)/4))
        if not(0<=i<s.n and 0<=j<s.n) or s.fora[i,j]: break
        ult=de+u*t
    return ult
def ponte_suspensa(s,a,b,cor,pedra=(120,114,122),larg=11):
    """Caminho de lajes que flutua entre duas ilhas, com pedras penduradas e lanternas."""
    a,b=np.array(a,float),np.array(b,float);d=b-a;L=math.hypot(d[0],d[2]);n=max(4,int(L/13));lado=np.array([-d[2],0,d[0]])/L;pt=[a+d*t+[0,min(9,L*.035)*math.sin(math.pi*t),0] for t in np.linspace(0,1,n+1)]
    for k,(u,v) in enumerate(zip(pt,pt[1:])):
        f=un(v-u);nn=un(np.cross(f,lado));nn=nn if nn[1]>0 else -nn;R=np.column_stack([np.cross(nn,f),nn,f]);c=(u+v)/2;l=np.linalg.norm(v-u)
        s.b((larg,1.7,l+.25),c-nn*.85,pedra,R,'Slate');s.b((larg*.34,.2,l*.8),c+nn*.05,mix(pedra,(255,255,255),.2),R,'Slate',0,'Traco')
        for e in(-1,1): s.b((1,1.5,l*.94),c+lado*e*(larg/2-.4)+nn*.6,mix(pedra,(0,0,0),.2),R,'Slate')
        if k%3==1: w=s.rng.uniform(4,8);s.b((w,w*1.3,w),c-[0,w*.8+1,0],mix(pedra,(40,34,44),.4),eul(*s.rng.uniform(-24,24,3)),'Rock',0,'Pedra');s.b((w*.5,w*1.2,w*.5),c-[0,w*1.7+1,0],mix(pedra,(40,34,44),.5),eul(*s.rng.uniform(-24,24,3)),'Rock',0,'Pedra')
        if k%4==2:
            for e in(-1,1): q=c+lado*e*(larg/2-.4);s.b((1.1,5,1.1),q+[0,3,0],mix(pedra,(0,0,0),.3),R,'Slate');s.b((1.5,1.7,1.5),q+[0,6.2,0],cor,R,'Neon',0,'Luz');s.aba(q+[0,7,0],2.7,2.7,.3,.3,1.2,.3,mix(pedra,(0,0,0),.35),'Slate','Pedra')
            s.luz(c+[0,6,0],cor,24,1)
    return pt
def de_json(arq):
    """Lê um .model.json como peças, para as arenas aparecerem no mapa e nas prévias."""
    import mover
    o=[]
    for p in mover.pecas(json.load(open(arq))):
        q=p['Properties'];f='Wedge' if p['ClassName']=='WedgePart' else 'Elip' if p.get('Children') else q.get('Shape','Block');c=q['CFrame']['CFrame']
        if q.get('Transparency',0)<.9: o.append(P('A',f,q['Size'],c['position'],np.array(c['orientation']),[v*255 for v in q['Color']],q.get('Material','SmoothPlastic'),q.get('Transparency',0),'Arena'))
    return o
ARENA=dict(origem='Altar',provaKoda='Arena',provaKira='Santuario',provaIron='Fortaleza')
def construir():
    R={};C={}
    for n in TODAS: R[n],C[n]=TODAS[n]()
    for n in SELO: R[n]=expandir(R[n],portas(n))
    c=Regiao('Caminhos',5);c.g='Pontes'
    def saida(n,p): x,z=R[n].saidas[p];return mundo(n,x,z,R[n].h(x,z)+.35)
    for n,g in SELO.items():
        a=math.radians(g);o=borda(R['origem'],(90*math.cos(a),90*math.sin(a)),(130*math.cos(a),130*math.sin(a)),5);ponte_suspensa(c,mundo('origem',o[0],o[1],.35),saida(n,rumo(n,'origem')),CORES_DA_ESCAMA[R[n].nome])
    for i,n in enumerate(VOLTA): m=VOLTA[(i+1)%6];ponte_suspensa(c,saida(n,rumo(n,m)),saida(m,rumo(m,n)),(255,214,150))
    for n,g in PROVAS.items():
        a=math.radians(g);o=borda(R[n],(64*math.cos(a),64*math.sin(a)),(100*math.cos(a),100*math.sin(a)),5);ponte_suspensa(c,saida('aokiri',rumo('aokiri',n)),mundo(n,o[0],o[1],.35),(255,190,104))
    return R,C,c
def mapa(R,C,c):
    """Desenha o mundo de cima e guarda como texto, uma cor por letra."""
    k=.3;x0,z0,x1,z1=-1260,-1386,1264,1580;W,Hh=int((x1-x0)*k),int((z1-z0)*k);sup=2;T=Image.new('RGBA',(W*sup,Hh*sup),(0,0,0,0))
    luz=dict(sol=(-.5,.72,-.45),cor=(.95,.88,.74),amb=(.62,.62,.66),zenite=(1,1,1),nevoa=(1,1,1),dist=(1e8,2e8),lanterna=0)
    for n in ONDE:
        s=R[n];L=list(s.L);(ox,oz),g=ONDE[n]
        if n in ARENA:
            for p in de_json(f'{RZ}/src/mundo/{ARENA[n]}.model.json'): p.pos=p.pos-np.array([ox,0,oz]);s.L.append(p)
        ce=Cena(s,{**luz,'agua':C[n].get('agua',(80,140,170))});s.L=L;im=Image.fromarray(ce.topo(k*sup)).rotate(g,expand=False);T.alpha_composite(im,(int((ox-s.meio-x0)*k*sup),int((oz-s.meio-z0)*k*sup)))
    from PIL import ImageDraw,ImageFilter
    pt=ImageDraw.Draw(T)
    for p in c.L:
        if p.nome=='Forma' and p.tam[0]==11: q=[(p.pos+p.rot@np.array([a*5.5,0,b*p.tam[2]/2])) for a,b in((-1,-1),(1,-1),(1,1),(-1,1))];pt.polygon([((v[0]-x0)*k*sup,(v[2]-z0)*k*sup) for v in q],fill=(196,186,176,255))
    T=T.resize((W,Hh),Image.LANCZOS);A=np.asarray(T).astype(float);al=A[...,3]>110;cz=A[...,:3]
    tom=cz.mean(-1,keepdims=True);cz=np.clip((cz*.86+tom*.14)*np.array([1.05,1.,.92])*1.06,0,255);dentro=distance_transform_edt(al);cz=np.where((dentro<=1.6)[...,None],np.array([42,32,34]),cz)
    I=Image.fromarray(cz.astype('uint8')).quantize(84,method=Image.MEDIANCUT,dither=Image.NONE);pal=np.array(I.getpalette()[:84*3]).reshape(-1,3);ix=np.asarray(I)
    linhas=[''.join(AB[ix[i,j]+1] if al[i,j] else AB[0] for j in range(W)) for i in range(Hh)]
    em_pedacos('shared','MapaDoMundo','\t-- O mundo visto de cima: cada letra é um ponto, e "(" é vazio.\n\tlargura = %d,\n\taltura = %d,\n\tescala = %s, -- pontos por stud\n\tcanto = Vector2.new(%d, %d),\n\tcores = { %s },\n'%(W,Hh,k,x0,z0,', '.join('%d'%(r*65536+g*256+b) for r,g,b in pal)),linhas)
    v=np.dstack([pal[ix],al*255]).astype('uint8');f=Image.new('RGBA',(W,Hh),(24,22,32,255));f.alpha_composite(Image.fromarray(v));f.save(RZ+'/Mapa previa.png');print('mapa',W,Hh)
def em_pedacos(pasta,nome,cab,linhas,limite=150000):
    """Grava uma pasta com init.luau (o que é pequeno) e p1, p2... com as linhas. Texto enorme num módulo só dá problema no Studio."""
    import shutil
    d=f'{RZ}/src/{pasta}/{nome}';shutil.rmtree(d,ignore_errors=True);os.path.exists(d+'.luau') and os.remove(d+'.luau');os.makedirs(d);ps=[[]];t=0
    for l in linhas:
        l="\t'"+l.replace("'","\\'")+"',"
        if t+len(l)>limite: ps.append([]);t=0
        ps[-1].append(l);t+=len(l)+1
    for i,p in enumerate(ps): open(f'{d}/p{i+1}.luau','w').write('-- Gerado por ferramentas/regioes/mundo.py. Não editar à mão.\nreturn {\n'+'\n'.join(p)+'\n}\n')
    open(f'{d}/init.luau','w').write('-- Gerado por ferramentas/regioes/mundo.py. Não editar à mão.\nlocal linhas: { string } = {}\n'+''.join(f'for _, l in require(script.p{i+1}) do\n\ttable.insert(linhas, l)\nend\n' for i in range(len(ps)))+'return {\n'+cab+'\tlinhas = linhas,\n}\n')
def luaV(v): return 'Vector3.new(%s)'%', '.join('%g'%round(float(x),1) for x in v)
def gerar():
    R,C,c=construir();os.makedirs(RZ+'/src/mundo/regioes',exist_ok=True);os.makedirs(RZ+'/src/terreno',exist_ok=True);lug=[];pon=[];an=[];raios=[];cac=[];mad=[]
    for n in ONDE:
        s=R[n];(ox,oz),g=ONDE[n];rot=giro(n);o=np.array([ox,0,oz]);zc=192
        if n in SELO:
            while any(s.fora[int((zc+f+s.meio)/4),int(s.meio/4)+e] for f in(-8,0,8) for e in(-2,0,2)): zc-=4
            onde=(0,zc);olha=(0,-1)
        elif n=='origem': onde=(0,92);olha=(0,-1)
        else: a=math.radians({'provaKoda':270,'provaKira':0,'provaIron':180}[n]);onde=(70*math.cos(a),70*math.sin(a));olha=(-math.cos(a),-math.sin(a))
        y=s.h(*onde);ch=mundo(n,*onde,y+3.5);ol=rot@np.array([olha[0],0,olha[1]])
        lug.append('\t\t{ id = "%s", centro = %s, raio = %d, chegada = %s, olha = %s },'%(s.nome,luaV(o),{'origem':120}.get(n,92 if n.startswith('prova') else 442),luaV(ch),luaV(ol)))
        for nome,x,z in PONTOS[n]: q=mundo(n,x,z,s.h(x,z));pon.append('\t\t{ nome = "%s", onde = %s },'%(nome,luaV(q)))
        if n in SELO:
            for (i_,t_,b_,x,z,rr),y_ in zip(s.cacas,s.base): cac.append('\t\t{ regiao = "%s", nome = "%s", bicho = "%s", centro = %s, raio = %d },'%(s.nome,t_,b_,luaV(mundo(n,x,z,s.h(x,z))),rr))
            for x,y_,z in s.madeiras: mad.append('\t\t{ regiao = "%s", item = "%s", onde = %s },'%(s.nome,MADEIRA[s.nome][0],luaV(mundo(n,x,z,y_))))
        for gr,(x,yy,z,v) in ANEIS.get(n,{}).items():
            if yy is None: yy=np.mean([p.pos[1] for p in s.L if p.g==gr and p.nome=='Anel'])
            an.append('\t\t{ regiao = "%s", grupo = "%s", centro = %s, giro = %s },'%(s.nome,gr,luaV(mundo(n,x,z,yy)),v))
        if n=='raiko': raios=[luaV(mundo(n,x,z,y)) for x,y,z in s.raios]
        if n=='aokiri':
            treino=mundo(n,-122,38,s.h(-122,38));b=s.b((26,1,22),(0,s.h(0,zc)+.1,zc),(120,116,126),None,'Slate',0,'Inicio')
        for p in s.L: p.pos=rot@p.pos+o;p.rot=rot@p.rot
        modelo(s.L,[lume(rot@np.array(p)+o,cor,al,fo) for _,p,cor,al,fo in s.luzes],s.nome)
        if n=='aokiri':
            f=f'{RZ}/src/mundo/regioes/{s.nome}.model.json';d=json.load(open(f));t=json.dumps(d,ensure_ascii=False,separators=(',',':')).replace('"Name":"Inicio","ClassName":"Part"','"Name":"Inicio","ClassName":"SpawnLocation"',1);d=json.loads(t)
            def acha(x):
                if x.get('Name')=='Inicio': x['Properties'].update(Neutral=True,Duration=0,Enabled=True)
                [acha(y) for y in x.get('Children',[])]
            acha(d);json.dump(d,open(f,'w'),separators=(',',':'),ensure_ascii=False)
        agua='nil' if s.agua is None else repr(float(s.agua));em_pedacos('terreno',s.nome,'\tcentro = Vector3.new(%d, 0, %d),\n\tlado = %d,\n\tagua = %s :: number?,\n'%(ox,oz,s.n,agua),terreno(s,g))
        print(s.nome,len(s.L),'peças',len(s.luzes),'luzes, chegada',np.round(ch,1))
    modelo(c.L,[lume(p,cor,al,fo) for _,p,cor,al,fo in c.luzes],'Caminhos');print('Caminhos',len(c.L))
    import mover
    chefes='\n'.join('\t\t{ nome = "%s", modelo = "%s", onde = Vector3.new(%d, 0, %d) },'%(t,m,*mover.LUGAR[m][1]) for m,t in(('Koda','Koda'),('Kira','Kira'),('Iron','Iron'),('Tenryu','Tenryū')))
    open(RZ+'/src/shared/Lugares.luau','w').write('-- Gerado por ferramentas/regioes/mundo.py. Não editar à mão.\n-- Onde fica cada coisa no mundo.\nexport type Lugar = { id: string, centro: Vector3, raio: number, chegada: Vector3, olha: Vector3 }\nexport type Caca = { regiao: string, nome: string, bicho: string, centro: Vector3, raio: number }\n\nreturn {\n\tlugares = {\n%s\n\t} :: { Lugar },\n\tpontos = {\n%s\n\t},\n\tchefes = {\n%s\n\t},\n\tcacas = {\n%s\n\t} :: { Caca },\n\tmadeiras = {\n%s\n\t},\n\taneis = {\n%s\n\t},\n\traios = { %s },\n\ttreino = %s,\n}\n'%('\n'.join(lug),'\n'.join(pon),chefes,'\n'.join(cac),'\n'.join(mad),'\n'.join(an),', '.join(raios),luaV(treino)))
    R,C,c=construir();mapa(R,C,c)
if __name__=='__main__': gerar()
