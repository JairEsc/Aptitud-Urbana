Índice de Aptitud Urbana

Método resumido:

-   Pesos: los pesos usados para combinar las variables (por ejemplo: localidad urbana, distancia a vialidades, pendiente, uso de suelo, riesgos y equipamiento) se definieron a partir de un análisis de jerarquía y ponderación para reflejar la importancia relativa de cada criterio.
-   Escalamiento de rásters: antes de la combinación, las capas ráster se estandarizan o transforman con `scale()` u otras transformaciones específicas de manera que cada capa aporte proporcionalmente al índice final. Cuando fue necesario se invirtió la señal de alguna capa, se limitaron valores extremos o se aplicaron transformaciones (por ejemplo log) para asegurar coherencia en la dirección y en la escala del aporte.
-   Combinación: el índice final se calcula como la suma ponderada de las capas preprocesadas. El script `aptitud_urbana.R` contiene las transformaciones y pesos aplicados de forma explícita.
-   Salida: el resultado se guarda como ráster de aptitud.

Para detalles reproducibles y el flujo exacto de preprocesamiento (transformaciones, límites y señales), consulte el script `aptitud_urbana.R` en este repositorio. Los datos de entrada se encuentran en la carpeta `inputs/`.

Para su visualización, se muestra información del municipio y las coordenadas al sobrepasar el mouse (hover), mientras que al click se muestra el intervalo de valores de la zona clickeada y su clasificación categórica de acuerdo a quantiles.
