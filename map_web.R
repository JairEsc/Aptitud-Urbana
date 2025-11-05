library(leaflet)
library(leaflet.extras)
library(leafem)
library(leaflegend)
library(raster)
library(htmlwidgets)
library(htmltools)
aptitud_urbana="accesibilidad_5.tif" |> raster()
##Vamos a reutilizar un corte discreto para mejor visualización. Trataré de generalizarlo
cortar_intervalos=function(cortes_simples,num_cortes){
  copia_cortes=cortes_simples[1]
  for(id in 1:(length(cortes_simples)-1) ){
    lim_inf=cortes_simples[id]
    lim_sup=cortes_simples[id+1]
    delta=(lim_sup-lim_inf)/num_cortes
    for(salto_i in 1:num_cortes){
      copia_cortes[length(copia_cortes)+1]=lim_inf+salto_i*delta
    }
  }
  return(copia_cortes)
}
cortar_intervalos(c(0,.1,.4,.6,.9,1),5)
cortes_generalizados=quantile(x = acces_5_simple |> getValues(),cortar_intervalos(c(0,.1,.4,.6,.9,1),5),na.rm=T)

acces_5_p_mapa <- cut(
  x = acces_5,
  breaks = cortes_generalizados,
  include.lowest = TRUE,
  right = T 
)
#source("../../Reutilizables/Postgres_BUIG/conexion_buig.R")
municipios=read_sf("../../Reutilizables/Cartografia/municipiosjair.shp")
max_raster=raster::maxValue(acces_5_p_mapa)
min_raster=raster::minValue(acces_5_p_mapa)
paleta_p_mapa=colorNumeric(palette = "Spectral",reverse = T,c(min_raster,max_raster+0.0000001),na.color = NA)
paleta_p_mapa(max_raster+0.000000001)
#paleta=colorNumeric(palette = "Greens")

readme_content_html <- readLines("README.html", warn = FALSE) |>
  paste(collapse = "\n")
modal_content <- tags$div(
  # El contenido del README renderizado se inserta aquí
  HTML(readme_content_html),
  
  # El botón de cerrar
  tags$button(
    "Cerrar", 
    onclick = "document.getElementById('infoModal').style.display='none'",
    style = "margin-top: 15px; padding: 10px 20px; cursor: pointer;" # Estilo para que el botón se vea bien
  )
)



m=leaflet() |> addTiles() |> 
  addPolygons(data=municipios,color = "white",fillColor = NA,opacity = 0.7,weight = 2,label = municipios$NOM_MUN,group = "municipios") |> 
  addRasterImage(acces_5_p_mapa,layerId ='myRaster', colors =paleta_p_mapa ) |> 
  addLegendNumeric( pal = colorNumeric('Spectral',reverse = T, seq(min_raster,max_raster,0.01)) , values = seq(min_raster,max_raster,0.01), position = 'bottomright', title = 'Aptitud Urbana', orientation = 'horizontal', shape = 'rect', decreasing = T, height = 20, width = 200,labels = c("Baja","Alta"),tickLength = 0) |> 
  addSearchFeatures(targetGroups = "municipios") |> 
  addLogo(img ="https://raw.githubusercontent.com/JairEsc/Gob/main/Otros_archivos/imagenes/fondo_transparent.png" ,width = "400px",height = "122px",position = "bottomleft"  ) |> 
  addPolygons(
    data = poligonos_accesibilidad_c_mun |> st_transform(st_crs("EPSG:4326")),
    fillColor = NA,
    color = NA,
    fillOpacity = 0,
    opacity = 0,
    label = ~paste0(NOM_MUN),
    popup = ~paste(
      "Municipio: ", NOM_MUN,
      "<br>Intervalo de aptitud: ", Intervalo_Valor,
      "<br>Categoría de Aptitud: ",
      # Usar case_when para la lógica vectorizada
      dplyr::case_when(
        Intervalo_Valor == "[-0.17, 0.51)" ~ "Bajo",
        Intervalo_Valor == "[0.51, 0.85)" ~ "Medio-Bajo",
        Intervalo_Valor == "[0.85, 1.15)" ~ "Medio",
        Intervalo_Valor == "[1.15, 1.61]" ~ "Medio-Alto",
        Intervalo_Valor == "[-1.76, -0.17)" ~ "Alto",
        TRUE ~ "Sin Clasificar" # Condición por defecto (opcional)
      )
    )
  )|> 
  leafem::addMouseCoordinates() |> addEasyButton(
    easyButton(
      icon = "fa-info-circle",
      title = "Información",
      onClick = JS("function(btn, map){ 
      var modal = document.getElementById('infoModal');
      if (modal) {modal.style.display = 'block';
      };
    }")
    )
  ) |> 
  prependContent(
    tags$div(
      id = "infoModal",
      class = "modal",
      style = "display:none; position:fixed; top:20%; left:20%; width:60%; background:white; padding:20px; border:2px solid black; z-index:1000; overflow-y: auto;", # Added overflow-y: auto for scroll if content is long
      modal_content)
  ) |> 
  onRender(
    "function(el, x) {
      document.addEventListener('click', function (e) {
      if(e.target.className != 'modal'){
         document.getElementById('infoModal').style.display='none'
      }
    }, false);
    }"
  )
  
m

m |> htmlwidgets::saveWidget("index.html",selfcontained = T,title = "Urbana")
