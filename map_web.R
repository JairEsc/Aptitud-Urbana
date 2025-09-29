library(leaflet)
library(leaflet.extras)
library(leafem)
library(leaflegend)
library(raster)
library(htmlwidgets)
"inputs/uso_suelo_r.tif" |> raster()->uso_de_suelo
#plot(uso_de_suelo)
"inputs/loc_urb_r.tif" |> raster()->influencia_urbana
"inputs/riesgos_r.tif" |> raster()->riesgo
"inputs/equip_r.tif" |> raster()->instalaciones
"inputs/pendiente.tif" |> raster()->pendiente

aptitud_urbana="accesibilidad_5.tif" |> raster()
aptitud_urbana[aptitud_urbana< -1.2 & !is.na(aptitud_urbana)]=-1.2
#values(aptitud_urbana)
source("../../Reutilizables/Postgres_BUIG/conexion_buig.R")
municipios=st_read(buig,"limite_municipal")
aptitud_urbana=
  aptitud_urbana*0.17+
  (uso_de_suelo |> scale())*0.23+
  (influencia_urbana |> scale())*0.25+
  (riesgo |> scale())*0.05+
  (instalaciones |>scale() )*0.1+
  (pendiente |> scale())*0.2
max_raster=raster::maxValue(aptitud_urbana)
min_raster=raster::minValue(aptitud_urbana)


m=leaflet() |> addTiles() |> 
  addPolygons(data=municipios,color = "white",fillColor = NA,opacity = 0.7,weight = 2,label = municipios$nomgeo,group = "municipios") |> 
  addRasterImage("accesibilidad_5.tif" |> raster(),colors = colorNumeric(palette = "Spectral",reverse = T,domain = values(aptitud_urbana),na.color = NA)) |> 
  addLegendNumeric( pal = colorNumeric('Spectral',reverse = T, seq(min_raster,max_raster,0.01)) , values = seq(min_raster,max_raster,0.01), position = 'bottomright', title = 'Aptitud Urbana', orientation = 'horizontal', shape = 'rect', decreasing = T, height = 20, width = 200,labels = c("Baja","Alta"),tickLength = 0) |> 
  addSearchFeatures(targetGroups = "municipios") |> 
  addLogo(img ="https://raw.githubusercontent.com/JairEsc/Gob/main/Otros_archivos/imagenes/laboratorio_planeacion.png",position ="bottomleft" ,width = "300px",height = "92px"  )
m


m |> htmlwidgets::saveWidget("index.html",selfcontained = T,title = "Urbana")
