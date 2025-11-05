###Este código es una readaptación de "aptitud_urbana" de septiembre 2024

library(sf)
library(raster)
library(dplyr)

pendiente=raster("inputs/pendiente.tif")
base =pendiente
hist(pendiente)
pendiente[pendiente>180]=pendiente[pendiente>180]-180
#shapes
equip=raster("inputs/equip_r.tif")
loc_urb=raster("inputs/loc_urb_r.tif")
riesgos=raster("inputs/riesgos_r.tif")
#uso_suelo_previo=read_sf("rasters/aptitud urbana/APTITUD_URBANA/usyv_conservacion.shp")
uso_suelo=raster("inputs/uso_suelo_r_nuevo.tif")
#vialidades=read_sf("../../ASUS Gamer Jair/rasters/aptitud urbana/APTITUD_URBANA/VIALIDADES_IMPORTANTES.shp")

#equip_r=raster("rasters/aptitud urbana/rasters/equip_r.tif")

vialidades_r=raster("inputs/vialidades_r.tif")
vialidades_r_d=distance(vialidades_r,)
#plot(vialidades_r_d,main='Vialidades_distance')

library(tmap)
plot(loc_urb,main="localildad urbana distance")
plot(pendiente,main="Pendiente")
plot(vialidades_r_d,main='Vialidades_distance')
plot(uso_suelo,main='Uso de Suelo')
plot(equip,main='Equipamiento')
plot(riesgos,main='Riesgos')

#Supón que tenemos los raster a utilizar y tenemos pesos
#localidad_urbana,vialidades_dist,pendiente,uso_suelo,riesgos,Equipamiento
p=c(0.23,0.18,0.22,0.23,0.05,.09)
sum(p)
#estandarizamos los rasters, multiplicamos por el peso y sumamos
r1_loc_urb=-scale(loc_urb)
plot(r1_loc_urb,main="loc_urb")
r2_vialidades=-scale(vialidades_r_d)
plot(r2_vialidades,main='vialidades')
r3_pendiente=
  -abs(tan(pendiente*pi/180))
r3_pendiente[r3_pendiente<=-1.5]=-1.5
r3_pendiente=r3_pendiente*4

plot(r3_pendiente,main="pendiente")
r4_uso_suelo=uso_suelo/1.8
plot(r4_uso_suelo,main="uso de suelo")
r5_riesgos=scale(riesgos)
r5_riesgos[r5_riesgos>1]=1
plot(r5_riesgos,main="riesgos")
r5_riesgos=log(r5_riesgos+1)
r6_equip=-scale(equip)
plot(r6_equip,main="equipamiento")



Acces=p[1]*r1_loc_urb+
  p[2]*r2_vialidades+
  p[3]*r3_pendiente+
  p[4]*r4_uso_suelo+
  p[5]*r5_riesgos+
  p[6]*r6_equip
plot(Acces)

crs(Acces)=crs(pendiente)
writeRaster(Acces,"output/accesibilidad_5.tif")


#######
