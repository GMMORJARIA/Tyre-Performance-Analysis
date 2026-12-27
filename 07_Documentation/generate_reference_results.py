from pathlib import Path
import csv
import numpy as np
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

root=Path(__file__).resolve().parents[1]
out=root/'06_Results'
with (root/'01_Inputs/Reference/Tyre_Parameters.csv').open() as f:
    p={r['Parameter']:float(r['Value']) for r in csv.DictReader(f)}
F0=p['Fz0']
loads=np.array([1000,2000,3000,4500,6000])
cols=['#8a293b','#176e6b','#40598c','#66666e','#b37238']
plt.rcParams.update({'font.family':'DejaVu Sans','font.size':12,'axes.labelsize':13,
    'axes.titlesize':15,'axes.linewidth':.8,'axes.spines.top':False,
    'axes.spines.right':False,'figure.facecolor':'white','savefig.facecolor':'white',
    'axes.prop_cycle':plt.cycler(color=cols),'axes.grid':True,'grid.alpha':.18})
def mf(s,B,C,D,E):
    q=B*s
    return D*np.sin(C*np.arctan(q-E*(q-np.arctan(q))))
def long(k,z):
    z=np.maximum(z,0); r=np.maximum(z/F0,np.finfo(float).eps)
    D=p['mux0']*r**(-p['nx'])*z
    return mf(k,p['Bx'],p['Cx'],D,p['Ex']),D
def lat(a,g,z):
    z=np.maximum(z,0); r=np.maximum(z/F0,np.finfo(float).eps)
    ae=a+p['Kgamma']*g
    D=p['muy0']*r**(-p['ny'])*np.maximum(0,1-p['Cgamma']*g*g)*z
    tr=p['trail0']*r**(-p['nt'])*np.exp(-(ae/p['trailDecay'])**2)*(z>0)
    return mf(ae,p['By'],p['Cy'],D,p['Ey']),D,tr
def comb(k,a,g,z):
    x,dx=long(k,z); y,dy,tr=lat(a,g,z)
    scale=np.maximum(1,np.hypot(x/np.maximum(dx,np.finfo(float).eps),y/np.maximum(dy,np.finfo(float).eps)))
    x=x/scale; y=y/scale
    return x,y,-tr*y
def figure(x,y,title):
    fig,ax=plt.subplots(figsize=(9.3,5.4),layout='constrained')
    ax.set(xlabel=x,ylabel=y)
    ax.set_axisbelow(True)
    ax.set_title(title,loc='left',pad=26,weight='medium')
    ax.text(0,1.015,'Illustrative tyre model | assumed coefficients',transform=ax.transAxes,
        fontsize=10,color='#66666e',va='bottom')
    return fig,ax
def save(fig,name):
    fig.savefig(out/name,dpi=300)
    plt.close(fig)
k=np.linspace(-.25,.25,501)
a=np.deg2rad(np.linspace(-15,15,601))
for title,xx,xlabel,ylabel,fun,file in [
    ('Pure longitudinal slip',k*100,'Slip ratio [%]','Longitudinal force [N]',lambda F:long(k,F)[0],'TY_01_Longitudinal.png'),
    ('Pure lateral slip',np.rad2deg(a),'Slip angle [deg]','Lateral force [N]',lambda F:lat(a,0,F)[0],'TY_02_Lateral.png'),
    ('Pneumatic trail approximation',np.rad2deg(a),'Slip angle [deg]','Self-aligning moment [N m]',lambda F:comb(0,a,0,F)[2],'TY_07_Aligning_Moment.png')]:
    fig,ax=figure(xlabel,ylabel,title)
    for F in loads: ax.plot(xx,fun(F),lw=2,label=f'{F:g} N')
    ax.legend(loc='upper left' if 'moment' not in ylabel else 'upper right',frameon=False,ncol=1)
    save(fig,file)
z=np.linspace(1000,6000,101)
_,dx=long(0,z); _,dy,_=lat(0,0,z)
fig,ax=figure('Vertical load [N]','Friction amplitude [-]','Vertical load sensitivity')
ax.plot(z,dx/z,lw=2,label='Longitudinal')
ax.plot(z,dy/z,lw=2,label='Lateral')
ax.axvline(F0,color='#737373',ls='--',lw=1)
ax.text(F0+80,ax.get_ylim()[1]-.02,'Nominal load',va='top',color='#666666',fontsize=10)
ax.legend(frameon=False,loc='upper right')
save(fig,'TY_03_Load_Sensitivity.png')
fig,ax=figure('Slip angle [deg]','Lateral force [N]','Camber sensitivity at nominal load')
for g in [-5,-2.5,0,2.5,5]:
    ax.plot(np.rad2deg(a),lat(a,np.deg2rad(g),F0)[0],lw=2,label=f'{g:g}°')
ax.legend(loc='upper left',frameon=False)
save(fig,'TY_04_Camber.png')
fig,ax=figure('Slip angle [deg]','Lateral force [N]','Combined slip at nominal load')
for s in [0,.02,.04,.06,.108]:
    ax.plot(np.rad2deg(a),comb(s,a,0,F0)[1],lw=2,label=f'{s*100:g}% slip')
ax.legend(loc='upper left',frameon=False)
save(fig,'TY_05_Combined_Slip.png')
K,A=np.meshgrid(np.linspace(-.25,.25,81),np.deg2rad(np.linspace(-15,15,81)))
x,y,_=comb(K,A,0,F0); _,Dx=long(0,F0); _,Dy,_=lat(0,0,F0)
fig,ax=figure('Longitudinal force [N]','Lateral force [N]','Combined force envelope')
ax.scatter(x.ravel(),y.ravel(),s=7,c=cols[1],alpha=.23,edgecolors='none',label='Calculated slip combinations')
theta=np.linspace(0,2*np.pi,401)
ax.plot(Dx*np.cos(theta),Dy*np.sin(theta),c=cols[0],lw=2,label='Friction ellipse limit')
ax.set_aspect('equal',adjustable='box'); ax.set_xlim(-Dx*1.10,Dx*1.10); ax.set_ylim(-Dy*1.10,Dy*1.10)
fig.set_size_inches(7.6,7.4)
ax.legend(frameon=False,loc='upper center',bbox_to_anchor=(.5,-.12),ncol=1,fontsize=10)
save(fig,'TY_06_Friction_Ellipse.png')
# Same metrics as the MATLAB script
kp=np.linspace(0,.25,5001)
ap=np.deg2rad(np.linspace(0,15,5001))
rows=[]
for F in loads:
    x,dx=long(kp,F); y,dy,_=lat(ap,0,F); ix=np.argmax(x); iy=np.argmax(y)
    rows.append([F,x[ix],y[iy],kp[ix]*100,np.rad2deg(ap[iy]),x[ix]/F,y[iy]/F,
                 p['Bx']*p['Cx']*dx,p['By']*p['Cy']*dy])
with (out/'TY_Performance_Summary.csv').open('w') as f:
    w=csv.writer(f); w.writerow(['Fz_N','PeakFx_N','PeakFy_N','SlipAtPeak_pct','AngleAtPeak_deg','PeakMuX','PeakMuY','SlipStiffness_N_per_ratio','CorneringStiffness_N_per_rad'])
    w.writerows(rows)
h=1e-6; z=F0; _,Dx=long(0,z); _,Dy,_=lat(0,0,z)
x0,y0,m0=comb(.12,.12,0,0)
zc=np.array([1000,3000,6000]); _,dxc=long(0,zc); _,dyc,_=lat(0,0,zc)
xc,yc,_=comb(K,A,0,z); xp,yp,_=comb(k,0,0,z); xq,yq,mq=comb(0,a,0,z)
checks=[
    ('Zero slip',abs(long(0,z)[0])<1e-8 and abs(lat(0,0,z)[0])<1e-8),
    ('Longitudinal symmetry',np.max(abs(long(k,z)[0]+long(-k,z)[0]))<1e-8),
    ('Lateral symmetry',np.max(abs(lat(a,0,z)[0]+lat(-a,0,z)[0]))<1e-8),
    ('Longitudinal stiffness',abs((long(h,z)[0]-long(-h,z)[0])/(2*h*p['Bx']*p['Cx']*Dx)-1)<1e-6),
    ('Cornering stiffness',abs((lat(h,0,z)[0]-lat(-h,0,z)[0])/(2*h*p['By']*p['Cy']*Dy)-1)<1e-6),
    ('No contact',x0==y0==m0==0),
    ('Load sensitivity',np.all(np.diff(dxc)>0) and np.all(np.diff(dyc)>0) and np.all(np.diff(dxc/zc)<0) and np.all(np.diff(dyc/zc)<0)),
    ('Combined force limit',np.max(np.hypot(xc/Dx,yc/Dy))<=1+1e-8),
    ('Combined pure slip',np.max(abs(xp-long(k,z)[0]))<1e-8 and np.max(abs(yp))<1e-8 and np.max(abs(xq))<1e-8 and np.max(abs(yq-lat(a,0,z)[0]))<1e-8),
    ('Camber thrust sign',lat(0,np.deg2rad(3),z)[0]>0 and lat(0,np.deg2rad(-3),z)[0]<0),
    ('Aligning moment sign',np.all(yq*mq<=1e-8))]
with (out/'TY_Python_Reference_Checks.csv').open('w') as f:
    w=csv.writer(f); w.writerow(['Test','Passed']); w.writerows([(n,bool(b)) for n,b in checks])
assert all(b for _,b in checks),checks
assert all(np.isfinite(row).all() for row in rows)
print('Python reference checks:',len(checks),'PASS')
print('Nominal load metrics:',rows[2])
print('Friction amplitude reduction from 1000 to 6000 N:',1-rows[-1][5]/rows[0][5],1-rows[-1][6]/rows[0][6])
