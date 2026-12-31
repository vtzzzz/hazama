import math,numpy as np
CUBO=np.array([[x,y,z] for x in(-.5,.5) for y in(-.5,.5) for z in(-.5,.5)]);FC=[(0,1,3,2),(4,6,7,5),(0,4,5,1),(2,3,7,6),(0,2,6,4),(1,5,7,3)]
TC=np.array([CUBO[list(t)] for f in FC for t in((f[0],f[1],f[2]),(f[0],f[2],f[3]))])
WV=np.array([[-.5,-.5,-.5],[.5,-.5,-.5],[-.5,-.5,.5],[.5,-.5,.5],[-.5,.5,.5],[.5,.5,.5]]);TW=np.array([WV[list(t)] for t in((0,1,3),(0,3,2),(2,3,5),(2,5,4),(0,4,5),(0,5,1),(0,2,4),(1,5,3))])
def esfera(n=14,m=9):
    p=lambda i,j:(.5*math.sin(math.pi*j/m)*math.cos(2*math.pi*i/n),.5*math.cos(math.pi*j/m),.5*math.sin(math.pi*j/m)*math.sin(2*math.pi*i/n));return np.array([t for i in range(n) for j in range(m) for t in((p(i,j),p(i+1,j),p(i+1,j+1)),(p(i,j),p(i+1,j+1),p(i,j+1)))])
def cilindro(n=12):
    p=lambda i,x:(x,.5*math.cos(2*math.pi*i/n),.5*math.sin(2*math.pi*i/n));return np.array([t for i in range(n) for t in((p(i,-.5),p(i+1,-.5),p(i+1,.5)),(p(i,-.5),p(i+1,.5),p(i,.5)),((-.5,0,0),p(i,-.5),p(i+1,-.5)),((.5,0,0),p(i,.5),p(i+1,.5)))])
FO={'Block':TC,'Wedge':TW,'Ball':esfera(),'Elip':esfera(),'Cylinder':cilindro()}
