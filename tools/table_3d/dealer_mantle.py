"""Open-front mantle and double-faced hood for the seated dealer.

All sections use (distance from centre, height, distance toward the table).
The half patterns meet at the crown, never underneath the beard.
"""
from math import sin, cos, pi, exp
from mathutils import Vector
import bpy


def spline(points,t):
    i=max(0,min(int(t),len(points)-2))
    q=t-i
    a,b,c,d=(Vector(points[max(0,min(k,len(points)-1))]) for k in range(i-1,i+3))
    return b+.5*q*((c-a)+q*((2*a-5*b+4*c-d)+q*(-a+3*b-3*c+d)))


def smooth(a,b,x):
    t=min(1.,max(0.,(x-a)/(b-a)))
    return t*t*(3.-2.*t)


def pulse(x):
    return exp(-x*x)


class Cut:
    def __init__(self):
        self.positions=[]
        self.weights=[]
        self.faces=[]
        self.corners=[]
        self.materials=[]

    def panel(self,rows,selvage,repeat,reverse=False):
        # Warp follows the bound edge. Its arc length controls stitch spacing.
        n=len(rows)
        length=[0.]
        for a,b in zip(rows,rows[1:]):
            length.append(length[-1]+(a[selvage][0]-b[selvage][0]).length)
        if len(rows)%2:
            # Centre the raised dart on the seam at the brow.
            center=length[len(rows)//2]
            length=[u-center for u in length]
        w=len(rows[0])
        base=len(self.positions)
        for j,row in enumerate(rows):
            for p,influence in row:
                self.positions.append(p)
                self.weights.append(influence)
            if j==n-1:
                continue
            for i,(mat,v1,v2) in enumerate(repeat):
                scale=5.25 if mat==1 else 1.82
                u1,u2=length[j]*scale,length[j+1]*scale
                a=base+j*w+i
                face=[a,a+w,a+w+1,a+1]
                uv=[(u1,v1),(u2,v1),(u2,v2),(u1,v2)]
                if reverse:
                    face.reverse()
                    uv.reverse()
                self.faces.append(face)
                self.corners.append(uv)
                self.materials.append(mat)

    def finish(self,name,slots,bind,xyz):
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata([xyz(p) for p in self.positions],[],self.faces)
        mesh.update()
        ob=bpy.data.objects.new(name,mesh)
        bpy.context.scene.collection.objects.link(ob)
        for slot in slots:
            slot.use_backface_culling=False
            mesh.materials.append(slot)
        uv=mesh.uv_layers.new()
        for f,mat,values in zip(mesh.polygons,self.materials,self.corners):
            f.material_index=mat
            for li,value in zip(f.loop_indices,values):
                uv.data[li].uv=value
        bind(ob,lambda v:{'Head':self.weights[v.index],'Chest':1.-self.weights[v.index]})
        return ob


# Face line, turned under edge, side seam and back. The two long points
# of the hood return into the opening of the mantle below the shoulders.
FACE=[
 (0,2.316,1.001),(.125,2.245,.978),(.224,2.177,.937),(.310,2.070,.894),
 (.383,1.974,.848),(.447,1.804,.873),(.438,1.692,.900),(.366,1.576,.900),
 (.318,1.438,.863),(.275,1.246,.834),(.226,1.020,.779),
 (.184,.782,.738),(.130,.515,.722),(.086,.135,.771),(.073,-.395,.888)]
RIDGE=[
 (0,2.696,.243),(.203,2.653,.268),(.350,2.572,.261),(.454,2.470,.233),
 (.515,2.321,.215),(.547,2.135,.253),(.567,1.985,.299),(.604,1.855,.388),
 (.661,1.734,.471),(.627,1.580,.611),(.574,1.314,.784),
 (.495,.979,.816),(.408,.613,.741),(.306,.121,.770),(.247,-.395,.901)]
BACK=[
 (0,2.324,-.569),(.168,2.306,-.550),(.267,2.227,-.527),(.345,2.117,-.498),
 (.390,2.034,-.473),(.422,1.900,-.451),(.453,1.790,-.404),(.480,1.710,-.316),
 (.510,1.615,-.184),(.518,1.453,.014),(.545,1.295,.315),
 (.488,.928,.524),(.377,.585,.523),(.320,.123,.49),(.280,-.40,.52)]


def hood(cut):
    rows=[]
    count=14*6
    # Longitudinal stations from the back seam to the lip. Separate return
    # strips form the red lining, so a profile view retains the cloth thickness.
    ts=[i/12 for i in range(12)]+[1+i/20 for i in range(21)]
    sections=[(0,a,b) for a,b in zip(ts,ts[1:])]
    sections.extend([(3,0,1),(1,0,.07),(1,.07,.38),(1,.38,.69),(1,.69,.94),
                     (1,.94,1),(3,0,1),(1,-2,-1.54),(1,-1.54,-1),(2,0,.33),(2,.33,1),
                     (2,1,1.4),(2,1.4,1.8),(2,1.8,2.6)])
    for j in range(-count,count+1):
        t=abs(j)/6
        sign=-1 if j<0 else 1
        front=spline(FACE,t)
        crown=spline(RIDGE,t)
        back=spline(BACK,t)
        jaw=smooth(3,6,t)*(1-smooth(7,10,t))
        lapel=smooth(6,10,t)
        shoulder=pulse((t-8.0)/1.3)
        # The warp gathers where the hood meets the collar. Broad, biased
        # folds run back from the temples. Keep the aperture itself quiet.
        asym=sign*smooth(0.,2.5,t)
        front.x+=asym*(.018*jaw-.008*shoulder)
        front.y+=asym*(.016*jaw+.009*lapel)
        front.z+=.022*asym*shoulder
        out=Vector((smooth(0,4,t),1.-smooth(.2,4.4,t),0)).normalized()
        width=.046+.020*jaw+.063*lapel
        edge=front+out*width
        edge.z-=.014
        turn=front-out*(.010+.078*jaw+.023*lapel)
        turn.z-=.060+.080*(1.-lapel)
        under=turn-out*(.076+.014*lapel)
        under.z-=.266-.132*lapel
        row=[]

        def add(p):
            pt=p.copy()
            pt.x*=sign
            wt=smooth(1.24,1.864,pt.y)
            row.append((pt,wt))

        # Tuck extra cloth into the forward fold above the shoulder. Avoid
        # a radial perturbation of the face opening.
        for u in ts:
            k=max(0,u-1.)
            f=spline([back,crown,edge],u)
            bell=sin(pi*k)
            gathered=t+.88*k+.24*asym
            tuck=(.050*pulse((gathered-4.95)/.48)-.043*pulse((gathered-5.60)/.31)
                  +.041*pulse((gathered-6.75)/.67)-.040*pulse((gathered-7.40)/.32)
                  +.060*pulse((gathered-8.47)/.49)-.035*pulse((gathered-9.17)/.45))
            ridge=.064*pulse((k-.70-.044*asym-.050*sin(.91*t))/.118)
            valley=.066*pulse((k-.834-.034*asym-.047*sin(.91*t))/.072)
            piping=.026*pulse((k-.943)/.039)
            excess=(.070+.040*jaw+.027*shoulder)*bell+tuck*bell
            fluting=sin(2.6*t-1.85*k+.36*asym)*.012*bell
            f+=out*((excess+ridge-valley+piping+fluting)*(1-lapel*.92))
            f.z+=lapel*(.030*bell+.041*sin(pi*k*3-.55+asym*.31)*bell)+.036*bell*shoulder
            if t<2.65:
                f.y+=.048*bell*pulse(t/.68)+.009*bell*pulse(t/.16)
            add(f)
        for fraction,raise_z in [(0,.008),(.06,.013),(.38,.019),(.69,.025),(.94,.022),(1.,.017)]:
            v=edge.lerp(front,fraction)
            v.z+=raise_z
            add(v)
        add(front+Vector((0,0,-.004)))
        add(front.lerp(turn,.46)-out*(.009+.018*jaw))
        add(turn)
        add(turn.lerp(under,.5))
        add(under)
        # Enclose the inside of the hood to the centre back seam. Run
        # the return behind the ears and tuck it into the robe at the chest.
        mid=under.lerp(back,.48)
        mid.x+=.055*smooth(1.,4.,t)
        add(mid)
        add(back)
        add(Vector((back.x*.002,back.y,back.z-.007-.42*smooth(8.,11.,t))))
        rows.append(row)
    cut.panel(rows,len(ts)+3,sections)


# Two pieces fitted over each arm hole. Each cross section travels from
# the high neck across the shoulder to the turned hem. The hem tucks under
# the long lapel at the chest. The fall at the back is intentionally longer.
NECK=[(.123,-.38,.57),(.202,.585,.577),(.258,.954,.598),(.314,1.259,.646),
      (.360,1.468,.625),(.383,1.677,.545),(.417,1.818,.390),(.406,1.862,.17),
      (.398,1.823,-.130),(.325,1.774,-.331),(.219,1.629,-.418),(0,1.550,-.454)]
HEM=[(.415,-.37,.775),(.572,.525,.656),(.665,.821,.726),(.768,1.041,.802),
     (.905,1.224,.768),(1.083,1.374,.668),(1.219,1.467,.481),(1.205,1.563,.255),
     (1.145,1.548,-.095),(1.086,1.419,-.369),(.927,.948,-.556),(0,.52,-.669)]


def cape(cut,side,upper):
    rows=[]
    ts=[i/24 for i in range(24)]+[1.]
    sections=[(0,a,b) for a,b in zip(ts,ts[1:])]
    sections.extend([(2,0,1),(1,0,.16),(1,.16,.51),(1,.51,.85),(1,.85,1),(2,0,1),(0,0,.08)])
    for j in range(11*7+1):
        t=j/7
        start=spline(NECK,t)
        end=spline(HEM,t)
        normal=Vector((.16*sin(pi*t/11),sin(pi*smooth(4.,10.5,t)),cos(pi*smooth(4.,10.5,t)))).normalized()
        axis=(end-start).normalized()
        ax=(axis-normal*axis.dot(normal)).normalized()
        row=[]
        weight=.16*smooth(1.37,1.8,start.y)
        def add(p,k):
            p.x*=side
            row.append((p,weight*(1-k)**3))
        span=.72+.100*sin(t-.60) if upper else 1.
        depth=smooth(1.,4.,t)
        def drape(k):
            a=k*span
            tension=k+.036*sin(.72*t+side*.83)+.023*sin(t*1.62-.25*side)
            roll=.044*pulse((tension-.315)/.106)-.028*pulse((tension-.452)/.048)
            roll+=.052*pulse((tension-.675)/.098)-.024*pulse((tension-.814)/.068)
            cap=.186*pulse((t-6.9)/1.62)+.095*pulse((t-4.64)/1.67)
            pleat=.029*sin(5.34*t-2.6*a+side*.52)*pulse((t-2.62)/1.91)
            gathered=(cap+pleat+roll)*sin(pi*a)
            offset=(.063+.006*depth)*smooth(.02,.58,k) if upper else 0.
            rise=.029*pulse((k-.93)/.061)-.017*pulse((k-.86)/.045)
            p=start.lerp(end,a)+normal*(gathered+offset+rise)
            p.x*=1+.021*sin(t*.85+side*.97)*sin(pi*k)
            return p
        for u in ts:
            add(drape(u),u)
        base=drape(1.)
        width=.035 if upper else .056
        for a,lift in [(0,.008),(.16,.012),(.51,.013),(.85,.011),(1.,.006),(1.,-.012),(.68,-.055)]:
            add(base+width*ax*a+normal*lift,1.)
        rows.append(row)
    cut.panel(rows,len(ts)+2,sections,reverse=side<0)


def make(bind,xyz):
    mats=bpy.data.materials
    cloth=Cut()
    hood(cloth)
    cloth.finish('Cowl',[mats[n] for n in ('Midnight','Oxblood','Shadow','Burnished')],bind,xyz)
    mantle=Cut()
    for side in (-1,1):
        for layer in (False,True):
            cape(mantle,side,layer)
    mantle.finish('Mantlet',[mats[n] for n in ('Aubergine','Oxblood','Burnished')],bind,xyz)
