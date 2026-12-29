-- Material roles and wardrobe switches correspond to the objects in Shinobi.blend.
local Dress={}
function Dress.palette(l,eye)
 local hair=({"201932","e8e4ed","8b233d","272850","ffcc29","18253e","1d2e4a"})[l[2]+1]
 if l[20]>0 then hair=({"161a29","e1e2eb","752741","ad5445","f5c549","24566b","7f6da9","f39eb3","663925","459384","4573bd"})[l[20]] end
 local body=({"263353","455969","dbdfcf","205777","a92c26","33475b","3e5069","755148"})[l[4]+1]
 local band=({"29223b","b12d35","deb967"})[l[3]+1]
 local cloth=({body,"832e3d","306667","fff4d8","514287","1b2131","436fb3","d98242","ae566f","637c47","883e22","92cbd1"})[l[12]+1]
 return {
  hair=hair,iris=eye>=10 and "ffffff" or ({"34bcca","e99930","83dd8b","ae82ff","cf3340","6396fc","76503e","bbcdd8","e986b4","323143"})[l[7]+1],
  rim=Color3.fromHex(hair):Lerp(Color3.fromHex("a0c9ff"),.33):ToHex(),
  line="251629",irisLow=l[7]==4 and "ff8163" or "fff2c4",
  lustre=hair,skin=({"ffe3cb","cc8962","754336","f8ceaf","ae6644","542f2a"})[l[1]+1],band=band,
  cloth=cloth,
  accent=({"ed3d31","25c5be","ffc142","956adb"})[l[5]+1],trim=({"ecddbe","74cdb9","d28c55"})[l[6]+1],
  trouser=({body,"38273e","39494d","e1d7bc","1d2449","1a1924","426598","76513c","763344","3a665a","524080","8e979d"})[l[13]+1],
  shoe=({band,"70413e","bda36d","f6e5ce","26aaaf","191927","813340","425481","4c6953","976799"})[l[14]+1],
  scabbard=({"171933","bb3539","7851c5","e09732"})[l[15]+1],
  collar=l[4]==5 and l[12]==0 and l[2]==6 and "eefbff" or cloth,
 }
end
function Dress.parts(l,eye,desc)
 local hair,outfit,gear,beard=l[2],l[4],l[15],l[18]
 local cut=l[21] or 0
 local mark=l[24] or 0
 local opts={
  ClassicWrap=cut==0,SlimTape=cut==1,WideTie=cut==2,FieldBag=cut==3,FieldBelt=cut==3,
  Hood=outfit==6,WrapShirt=outfit==7,Frog=outfit~=7,Panel=outfit~=7,
  RavenLight=false,Kite=hair==6,OldLocks=hair<4,Sun=hair==4,Night=hair==5,Swift=hair==3,Raven=hair==0,Maple=hair==2,Bun=hair==1,
  Mouth=false,Nose=false,LidShut=true,IrisDot=eye<10 and l[7]==4,
  BeardPoint=beard==1 or beard==2,BeardLine=beard==2,Whisker=beard==2 or beard==3,
  Vow=l[16]==2,RoadScroll=l[16]==1,Mala=l[16]==3,SleeveBand=l[17]==2,
  ShoeBase=l[19]~=1,Laces=l[19]==0,Sandal=l[19]==1,Greave=l[19]==2,
  SwordGrip=gear<2,Scabbard=gear<2,Crossed=gear==2,Glaive=gear==3,
  Scarf=outfit<4,Peak=outfit==4 or outfit==5,Flap=outfit==0 or outfit==1 or outfit==2 or outfit==4,Reed=outfit==3 or outfit==5,
  Pearl=mark==2 or mark==0 and l[1]==1,Cheek=mark==3 or mark==0 and l[1]==2,Frost=outfit==2,Trail=outfit==1,Mask=outfit==2,
 }
 local colors=Dress.palette(l,eye)
 local out={}
 for i,rec in ipairs(desc.parts) do
  local joint,name,mat,hex=rec[1],rec[2],rec[3],rec[4]
  local keep=not (eye>=10 and mat=="irisLow")
  if joint=="Hachimaki" or joint=="KnotL" or joint=="KnotR" then keep=l[17]<=1 end
  if joint=="Ribbon0" or joint=="Ribbon2" then keep=outfit<4 end
  for key,yes in pairs(opts) do
   if not yes and string.sub(name,1,#key)==key then keep=false break end
  end
  if name=="Mouth"..l[8] or name=="Nose"..l[9] or name=="NoseShade"..l[9] then keep=true end
  if name:find("^Trouser") then keep=name==({"Trouser","TrouserSlim","TrouserWide","TrouserField"})[cut+1] end
  if joint=="Lids" then
   local variant=name:find("Quiet") and 1 or name:find("Flare") and 2 or 0
   local selected=(l[22] or 0)>0 and l[22]-1 or hair==5 and 1 or hair==4 and 2 or 0
   if selected~=variant then keep=false end
  end
  if keep then
   local c=colors[mat] or hex
   if (joint=="Lids" or joint=="Head") and mat=="ivory" then c="fff9ff"
   elseif name:find("^Trouser") then c=colors.trouser
   elseif name:find("^Scabbard") then c=colors.scabbard
   elseif name=="PeakCollar" then c=colors.collar
   elseif mat=="band" and (name:find("^Shoe") or name:find("^Sandal") or name:find("^Greave")) then c=colors.shoe end
   out[i]=c
  end
 end
 return out
end
return Dress
