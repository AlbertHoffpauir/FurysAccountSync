![Fury's Account Sync](docs/images/banner.png)

# Fury's Account Sync

[English](README.md) | [Deutsch](README.de.md) | [Français](README.fr.md) | **Español** | [Русский](README.ru.md) | [日本語](README.jp.md) | [简体中文](README.zh.md)

**Sitio web:** guías, vídeos y novedades. [toolset.furyous.me](https://toolset.furyous.me/addons/accountsync.html) (en inglés)

*Traducción automática del README en inglés. Si hay diferencias, vale el original en inglés. El addon muestra sus textos en el idioma de tu cliente del juego.*

**Sobre la IA:** el código de este addon se escribió con la ayuda de un asistente de programación con IA (Claude de Anthropic), a partir de mis diseños e instrucciones. Pruebo cada versión en el juego con mis propias cuentas antes de publicarla, y la mantengo. Por favor, informa de cualquier problema en los comentarios.

<!-- md-only -->
**Configura una cuenta. Las demás la copian.**
<!-- /md-only -->

Configurar el juego igual una y otra vez lleva una eternidad. Account Sync lo hace por ti. Tiene tres tareas, y usas las que necesites:

- **Varias cuentas en este PC.** Configura una cuenta como te gusta. Tus otras cuentas la copian: ajustes del juego, teclas, aspecto del chat, ajustes de addons y dónde están tus ventanas. Tú eliges qué.
- **Varios personajes en una cuenta.** El juego guarda las teclas, los ajustes y el sitio de la ventana de chat para cada personaje por separado. Tres interruptores dan los mismos a todos tus personajes. Esto funciona también con una sola cuenta.
- **Perfiles de ajustes.** Guarda los ajustes del juego con un nombre, como Grabación, cambia a él, y vuelve a lo normal con un clic.

Nada cambia en ninguna cuenta hasta que lo digas allí.

**Tutorial en vídeo:** mira cómo funciona todo en mi vídeo. [Verlo en YouTube](https://youtube.com/live/HGjhkhiogR4) (en inglés).

## Lo que necesitas

Necesitas dos pequeñas bibliotecas. Son gratis, y el addon no se carga sin ellas. Busca cada una en Minion e instálala.

- [LibAddonMenu-2.0](https://www.esoui.com/downloads/info7-LibAddonMenu.html) (versión 43 o más nueva). Crea la página de ajustes.
- [LibFury](https://www.esoui.com/downloads/info5161-LibFury.html) (2026.12.29.08 o posterior). Contiene el aspecto, las ventanas emergentes y las ventanas de ajustes que comparten todos los addons de Fury.

El addon está hecho para teclado y ratón. No está hecho ni probado para el modo mando.

## Tus primeros diez minutos

1. Instala el addon y las dos bibliotecas en este PC. Todas las cuentas de este PC usan la misma carpeta de addons, así que solo lo haces una vez.
2. Inicia sesión en tu **cuenta principal**: aquella a la que deben parecerse las demás.
3. Escribe `/fas` y pulsa Intro. Se abre la ventana, y la primera vez también se abre la guía **Empieza aquí**. Síguela.
4. Pulsa **Hacer principal esta cuenta** y luego **Tomar instantánea**. Una instantánea es una copia guardada de la configuración de la principal.
5. Cierra sesión. Inicia sesión en otra cuenta y escribe `/fas`. La ventana lista exactamente lo que cambiaría (**Ver cambios** vuelve a calcular la lista). Aún no ha cambiado nada.
6. ¿Te convence la lista? Pulsa **Aplicar a este personaje**.

Eso es todo. Para que los cambios posteriores lleguen solos, haz clic en **Al iniciar sesión** en esa cuenta hasta que diga **Preguntarme** o **Automático**.

## La guía «Empieza aquí»

Empieza aquí es una guía corta con los interruptores reales del addon. Lo que ajustas en la guía queda ajustado de verdad. Tiene 7 pasos y lleva unos 2 minutos.

- Se abre sola la primera vez que abres la ventana `/fas`.
- **Atrás**, **Siguiente** y **Saltar** están abajo. **Saltar** cierra la guía para siempre, la X solo por ahora. Haz clic en un punto para ir a cualquier paso.
- No cambia nada en ninguna cuenta hasta que tú lo digas allí. La instantánea automática lleva la etiqueta **(sugerida)** como un buen primer intento; sigue desactivada hasta que hagas clic en ella. Para empezar, solo están marcadas las cosas seguras de copiar: las páginas de ajustes del juego, los atajos y el aspecto del chat.
- El último paso muestra qué está activado y qué no.
- El primer y el último paso tienen un botón para el vídeo de introducción.
- ¿Otra vez? Haz clic en **Empieza aquí** en la barra de título de la ventana, o escribe `/fas start`.

Los 7 pasos:

1. **Te damos la bienvenida a Fury's Account Sync**: ¿Más de una cuenta en este PC? Configura una a tu gusto. Las demás la copian.
2. **Elige tu principal y toma una instantánea**: La cuenta principal es a la que deben parecerse las demás.
3. **Qué copiar**: Marca lo que tus otras cuentas copian de la principal. Estas son las seguras.
4. **Las dos que piden cuidado**: Estas dos pueden hacer más, por eso empiezan sin marcar. Cada una termina con una recarga, y una ventana pregunta antes.
5. **Cópialo en otra cuenta**: Inicia sesión en otra cuenta. Mira lo que cambiaría. Luego copia.
6. **Si algo va mal**: Que no cunda el pánico. Puedes recuperar las cosas.
7. **Todo listo**: Buen trabajo. Así están las cosas.

## Cómo funciona

Todas las cuentas del mismo PC comparten el archivo guardado de este addon. Tu cuenta principal toma una instantánea de su configuración. Tus otras cuentas la copian cuando inician sesión.

- En la principal, la ventana te avisa cuando algo ha cambiado desde la última instantánea, para que sepas cuándo tomar una nueva. O activa **Tomar instantánea automáticamente** y olvídate. Toma una nueva cada vez que cierras sesión, recargas o cambias de zona.
- En la principal, la ventana también lista tus otras cuentas y si tienen la instantánea más nueva.
- El juego guarda los ajustes, los atajos y los colores del chat **por personaje**. Así que cada personaje copia una vez. Con **Automático**, eso pasa solo la primera vez que cada personaje inicia sesión después de una instantánea nueva.
- El juego guarda ajustes, teclas y colores del chat **por personaje**. Así que cada personaje copia una vez. Con **Automática**, eso ocurre solo la primera vez que cada personaje inicia sesión después de una nueva instantánea.
- Después de copiar, la ventana lista lo que se copió, y todo lo que el juego no aceptó.
- Con el modo sigilo activado (un interruptor para todos los addons de Fury, en Fury's Command Center), las cuentas que elegiste ocultar aparecen como «Oculto» en la ventana.

**Al iniciar sesión** (en cada una de tus otras cuentas):

- **Desactivado:** no pasa nada solo. Abre `/fas` y pulsa Aplicar cuando quieras.
- **Preguntarme:** al iniciar sesión se abre la ventana, muestra lo que cambiaría y te espera.
- **Automático:** al iniciar sesión copia solo, una vez por cada personaje.

## Lo que puede copiar

Marca qué copiar en ajustes de Account Sync > 3. Qué copiar.

- **Las páginas de Ajustes del juego:** Mecánicas de juego, Cámara, Interfaz, Placas de nombre, Social, Combate y Accesibilidad. Cada página se puede marcar por separado.
- **Atajos**, incluidos los atajos de addons. El atajo de un addon se copia en cuanto ese addon está activado en la cuenta.
- **Aspecto del chat:** colores del chat, tamaño del texto del chat y cuánto se desvanece la ventana de chat.
- **Ajustes de addons** (empieza desactivado): los ajustes de la principal para cada addon marcado que está activado en la cuenta. Cosas como opciones, colores y posiciones de ventanas. Las estadísticas, registros y datos recogidos de un addon se quedan como los tiene cada cuenta. Los addons que solo guardan datos (inventarios, conocimientos, historial del gremio y similares) nunca se tocan.
- **Ventana de chat, medidores, rastreador de misiones y HUD** (empieza desactivado): dónde están la ventana de chat del juego, los medidores de FPS y latencia y el rastreador de misiones, y las ventanas del HUD que moviste en el propio editor de HUD del juego (la barra de acción, las barras de salud, los efectos, los marcos de grupo y similares).

Los gráficos y el sonido no se copian, porque todas las cuentas del mismo PC ya los comparten.

Copiar ajustes de addons o posiciones de ventanas termina con una recarga de la interfaz. Eso es lo que hace que los addons los carguen. Antes pregunta una ventana emergente. Si pulsas Cancelar, se cargan en tu próxima recarga o inicio de sesión.

**HarvestMap** también se copia: qué marcadores se muestran, los filtros, los tamaños y los colores. Necesita tener activados los "account-wide settings" de HarvestMap en la principal. Sus ubicaciones de marcadores recogidas no se tocan.

## Cuidado con los ajustes de addons

**Copiar ajustes de addons puede romper un addon.** Algunos addons guardan cosas que son de una sola cuenta o de un solo personaje junto con sus ajustes. Así que ve despacio:

1. En ajustes de Account Sync > 4. Qué addons, marca un addon.
2. Cópialo y luego revisa ese addon en el juego.
3. ¿Todo bien? Marca el siguiente.

Para empezar, solo está marcado un pequeño conjunto de addons conocidos. **Marcar solo el conjunto inicial** vuelve a eso. **Desmarcar todo** lo desmarca todo.

Un addon que no está en la lista se deja como está. En ajustes de Account Sync > **Addons que no están en la lista** puedes añadir uno por el nombre con el que guarda sus ajustes. Entonces se copia todo lo que guarda para toda la cuenta, datos incluidos, así que añade solo addons que guarden ajustes.

**Fury's Guild Toolset** está en la lista (como FuryGMT_SV) y marcado desde el principio. Sus ajustes se copian: interruptores, anuncios, mensajes, límites y posiciones de ventanas. Cada cuenta conserva sus propios registros del gremio (historial, rifas, solicitudes, avisos del banco), su propia lista de gremios con avisos (salvo que actives copiarla en Qué copiar), las reglas de los gremios en los que tu cuenta principal no está, su propia elección de si se abre un informe al iniciar sesión y su propia elección para lo que actúa solo: degradación automática, correos de confirmación de rifa enviados automáticamente y correos de bienvenida enviados sin clic. Los demás addons de Fury no necesitan copia: ya guardan un solo juego de ajustes para todas las cuentas del PC. Solo la copia dentro del juego hace esto; la herramienta de Windows deja en paz los addons de Fury.

## Los personajes de tu cuenta principal

El juego guarda los atajos, los ajustes del juego y la posición de la ventana de chat por separado para cada personaje. Así que una tecla o un ajuste que cambias en un personaje falta en los demás. Tres interruptores en ajustes de Account Sync > 1. Cuenta principal lo arreglan en tu cuenta principal. Todos empiezan desactivados. Ayudan aunque solo tengas una cuenta: hazla la principal y toma primero una instantánea.

- **Mismos atajos en todos los personajes de esta cuenta:** cada uno de los otros personajes de la cuenta principal toma los atajos del personaje principal cuando inicias sesión con él, tanto los del juego como los de addons. Pon tus teclas en el personaje principal. `/fas keys` las copia al momento.
- **Chat y medidores en el mismo sitio en todos los personajes:** cada uno de los otros personajes de la cuenta principal toma del personaje principal la posición y el tamaño de la ventana de chat, el medidor de FPS y latencia y el rastreador de misiones cuando inicias sesión con él. Una ventana emergente pide recargar la interfaz para que se vean. `/fas windows` los copia al momento.
- **Mismos ajustes del juego en todos los personajes de esta cuenta:** cada uno de los otros personajes de la cuenta principal toma los ajustes del juego y los colores, el tamaño del texto y el desvanecimiento del chat del personaje principal cuando inicias sesión con él (el Historial de botín, por ejemplo). Sigue las páginas marcadas en 3. Qué copiar. No hace falta recargar. El botón **Copiar ajustes aquí** o `/fas game` los copia al momento.

El personaje principal es el último con el que pulsaste **Tomar instantánea**. Las instantáneas automáticas solo vienen de él.

## Perfiles de ajustes

¿Quieres una configuración para jugar y otra para grabar? Guarda los ajustes del juego con un nombre y cambia entre ellos. También funciona con una sola cuenta, y no hace falta una cuenta principal.

1. Escribe `/fas` y haz clic en la pestaña **Perfiles**.
2. Escribe un nombre, marca lo que guarda el perfil y pulsa **Guardar y activar**. Lo que hay en ese momento sigue siendo tu ajuste normal. Después ajusta el juego como quieras y pulsa **Actualizar** para guardarlo en el perfil.
3. Más tarde, elige el perfil y pulsa **Cambiar**. **Volver a lo normal** deja a este personaje exactamente como estaba antes del primer cambio.

- **Lo que puede guardar un perfil:** ajustes del juego, atajos, aspecto del chat, posición de ventanas y sonido. La posición de ventanas y el sonido empiezan sin marcar. Los ajustes de vídeo no forman parte. Los ajustes de otros addons no se tocan.
- **Qué es distinto** muestra, ajuste por ajuste, en qué se diferencian dos perfiles, o un perfil y tu ajuste normal. La columna **Cambia para** dice si un ajuste cambia para este personaje, para todos los personajes de la cuenta o para todo el PC. Los ajustes de ratón, cámara y sonido, por ejemplo, los comparten todas las cuentas del PC.
- Un cambio actúa sobre el personaje en el que estás. **Actualizar** guarda cómo está el juego ahora en el perfil elegido. Antes pregunta, con el nombre del perfil.
- **La sincronización espera** en todas las cuentas de este PC mientras un personaje usa un perfil. Así, una configuración para grabar nunca acaba en tus otras cuentas. Sigue después de **Volver a lo normal**. Tus otros personajes reciben un aviso en el chat al conectarse, si habrían copiado o guardado algo.
- **Una sola ventana del juego mientras un perfil está activo.** El juego guarda en memoria los datos de los addons y los vuelve a escribir enteros. Una segunda ventana abierta antes del cambio puede sobrescribir tu ajuste normal guardado.
- Si la posición de ventanas es distinta, un cambio termina con una recarga de la interfaz. Antes pregunta una ventana emergente. Las ventanas de chat y el historial de botín de **Fury's Quality of Life** se mueven al momento, para todas las cuentas de este PC.

## Si algo va mal

- **Deshacer copias de addons** (ajustes de Account Sync, o `/fas undo`) restaura los ajustes de addons y las posiciones de ventanas que esta cuenta tenía antes de su primera copia. Funciona durante una semana después de esa primera copia.
- **Deshacer un addon:** escribe su nombre en el cuadro del mismo sitio, o `/fas undo NAME`. Solo ese addon vuelve atrás, y se desmarca.
- **Crear línea de informe** (ajustes de Account Sync > Si algo va mal, o `/fas report`): una línea para copiar y pegar en un comentario en ESOUI, con lo que salió mal. No contiene nombres de cuentas ni de personajes.
- La **herramienta de Windows** también puede restaurar una copia de seguridad.

## Si ya usas un addon que sincroniza ajustes

¿Tienes otro addon que sincroniza ajustes entre cuentas? Desactívalo para que los dos no entren en conflicto.

**Nota de compatibilidad.** Si tienes otro complemento que sincroniza los ajustes de la cuenta, desactívalo o apaga su sincronización. Un complemento así restaura sus propios ajustes y atajos guardados tras cada inicio de sesión. En la principal, eso puede borrar un cambio antes de que se tome la instantánea, y este addon te avisa allí. En una cuenta que copia la principal, deshace la copia, así que este addon no copia nada allí mientras esté activado, y lo dice.

## Arquetipos de personaje (pasan a Fury's Armory Toolset)

Los arquetipos de personaje pasan a [Fury's Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html), que hace los arquetipos mejor. Con Fury's Armory Toolset activado, tus arquetipos pasan a él como arquetipos compartidos y esta parte se hace a un lado. Tus arquetipos guardados aquí nunca se cambian.

Sin Fury's Armory Toolset, activa **Arquetipos de personaje** en los ajustes de Account Sync para tener una sección de arquetipos en `/fas`:

- **Guardar arquetipo** guarda con un nombre las barras de habilidades principal y secundaria, las estrellas de campeón, la rueda de accesos rápidos y el equipo puesto de este personaje.
- **Cargar arquetipo** pone un arquetipo guardado en el personaje en el que estás, fuera de combate. Todas las cuentas de este PC pueden cargarlo.
- Las casillas eligen qué se carga: barras de habilidades, estrellas de campeón, accesos rápidos, equipo. El equipo empieza desactivado. Se pone desde la bolsa del personaje. Vale una pieza del mismo objeto, rasgo y calidad.
- **Mostrar como texto** convierte un arquetipo en una línea de texto para copiar con Ctrl+C. **Añadir desde texto** añade un arquetipo pegado en el mismo cuadro.
- Todo lo que no encaja se omite y se lista: habilidades de otra clase, habilidades aún no desbloqueadas, estrellas de campeón no desbloqueadas, objetos que no están en la bolsa, recuerdos o monturas que no tienes. Si el personaje tiene otra transformación de una habilidad, se pone su propia transformación. Los puntos gastados en habilidades y en los árboles de campeón no se cambian.

## La herramienta de Windows (opcional)

Una herramienta de Windows aparte copia ajustes de addons con el juego cerrado. Úsala para addons que no están activados en una cuenta o no están en la lista de este addon, y cuando quieras antes una copia de seguridad completa. Consíguela con **Obtener las herramientas de Windows** en ajustes de Account Sync > Herramientas de Windows, o con el enlace de la página de ESOUI. Primero hace una copia de seguridad, muestra exactamente lo que va a cambiar, nunca copia datos de addons (inventarios, conocimientos, historial del gremio y similares) y puede deshacer.

## Solo cambia lo que tú le dices

Copiar ajustes de addons empieza desactivado. Una vez que lo activas, copia cuando pulsas **Aplicar**, o solo al iniciar sesión en una cuenta en la que tú mismo pusiste **Al iniciar sesión** en **Automático**. Solo cambia los ajustes guardados de otros addons, nunca su código. La herramienta de Windows no hace nada a menos que la ejecutes.

## Ajustes

Ábrelos con el engranaje de la ventana, o Ajustes > Addons > Fury's Account Sync, o `/fas settings`. Cada parte tiene su propia caja. Haz clic en una caja para abrirla. Las cuatro primeras están en el orden en que las configuras.

- **1. Cuenta principal:** hacer esta la principal, instantánea automática, mismos atajos, chat y medidores en el mismo sitio y mismos ajustes del juego en todos los personajes.
- **2. Esta cuenta:** qué pasa al iniciar sesión cuando la principal tiene una instantánea más nueva.
- **3. Qué copiar:** páginas de ajustes del juego, atajos, aspecto del chat, ajustes de addons, posiciones de ventanas.
- **4. Qué addons:** una casilla para cada addon cuyos ajustes se pueden copiar.
- **Deshacer copias de addons**, **Addons que no están en la lista**, **Arquetipos de personaje**, **Si algo va mal**, **Herramientas de Windows**, **Mensajes del chat** y **Tema** (tema de Fury o tema de ESO).

## Comandos

- `/fas` abre la ventana
- `/fas start` la guía Empieza aquí
- `/fas guide` cómo funciona, en una página
- `/fas snapshot` toma una instantánea (cuenta principal)
- `/fas apply` copia la instantánea de la principal a este personaje
- `/fas keys` en la cuenta principal: da a este personaje los atajos del personaje principal
- `/fas windows` en la cuenta principal: da a este personaje las posiciones de la ventana de chat y los medidores del personaje principal
- `/fas game` en la cuenta principal: da a este personaje los ajustes del juego y el aspecto del chat del personaje principal
- `/fas profile NAME` cambia este personaje a un perfil de ajustes
- `/fas normal` vuelve del perfil a tu ajuste normal
- `/fas undo` restaura los ajustes de addons y las posiciones de ventanas que la cuenta tenía antes de copiar
- `/fas undo NAME` restaura los ajustes de un addon y lo desmarca
- `/fas report` una línea para pegar en un comentario cuando algo va mal
- `/fas settings` o `/fassettings` abre los ajustes
- `/fas help` lista los comandos

**Tecla:** pulsa Esc, haz clic en **Controles** y luego en **Fury's Account Sync**. Allí puedes poner una tecla para abrir la ventana. Empieza sin tecla.

## Opcional: Fury's Command Center

Con [Fury's Command Center](https://www.esoui.com/downloads/info5131.html) instalado, este addon añade dos fichas a la barra del Command Center: cuentas sin sincronizar (activada desde el principio), y cuándo sincronizaste por última vez.

## Datos guardados

`SavedVariables\FurysAccountSync.lua`. Un solo archivo que comparten todas las cuentas de este PC. Nada sale de tu PC.

## Más de Fury

- [Fury's Addon Test Bench](https://www.esoui.com/downloads/info5329-FurysAddonTestBench.html) (alfa): para autores de addons y curiosos: qué addon lanza errores y cuál cuesta tiempo.
- [Fury's Armory Toolset](https://www.esoui.com/downloads/info5236-FurysArmory.html): más builds que huecos tiene la armería: variaciones ilimitadas de habilidades, barras, atributos, equipo y puntos de campeón, cargadas con una lista de comprobación paso a paso.
- [Fury's Character Toolset](https://www.esoui.com/downloads/info5078.html): todos tus personajes en un solo tablero: líneas de habilidades, artesanía, investigación, encargos diarios, monedero y equipo.
- [Fury's Command Center](https://www.esoui.com/downloads/info5131.html): una pequeña tira de contadores en vivo de todos tus addons de Fury (solicitudes, alertas de banco, encargos, espacio en la bolsa y más), y una ventana con una tarjeta para cada uno.
- [Fury's DPS Toolset](https://www.esoui.com/downloads/info5271-FurysDPSToolset.html) (beta): para DPS: una barra de rotación que muestra tu siguiente habilidad, una repetición de tu rotación después de cada combate, y dos hojas que dicen qué corregir primero.
- [Fury's Guild Toolset](https://www.esoui.com/downloads/info5063.html): la caja de herramientas de un oficial: alertas de banco, informes de miembros e inactividad, totales semanales del comerciante, sorteos, inscripciones a eventos y reclutamiento.
- [Fury's Healer Toolset](https://www.esoui.com/downloads/info5265.html) (beta): para sanadores: las ventajas del grupo de un vistazo, alertas de lo que el grupo necesita, y un desglose de cada combate y cada muerte.
- [Fury's Inventory Toolset](https://www.esoui.com/downloads/info5099.html): cada objeto que tienes en una sola lista, entre todos tus personajes, el banco y tus casas, con exportación a Excel.
- [Fury's Quality of Life](https://www.esoui.com/downloads/info5115.html): un addon lleno de pequeñas ayudas: tareas hechas por ti, alertas a tiempo, menos ventanas de confirmación, barras y ventanas propias, y un chat con memoria.
- [Fury's Tank Toolset](https://www.esoui.com/downloads/info5134-FurysTankTools.html): para tanques: un aviso cuando tu objetivo no está provocado, una lista de provocaciones con temporizadores, un medidor, tu mitigación frente a los límites, y un desglose completo de cada combate que guardes.

Todos gratis en ESOUI y en Minion.

<!-- md-only -->
## Descargas

- El addon: [ESOUI](https://www.esoui.com/downloads/info5106.html) o Minion.
- La herramienta de Windows: [FurysAccountSync-WindowsTool-0.2.12.zip](https://github.com/AlbertHoffpauir/FurysAccountSync/raw/main/downloads/FurysAccountSync-WindowsTool-0.2.12.zip). Descomprímela en cualquier sitio fuera de la carpeta AddOns del juego y haz doble clic en **Fury's Account Sync.cmd**.

## Licencia

Licencia: libre de usar y compartir con fines no comerciales bajo la [PolyForm Noncommercial License 1.0.0](LICENSE). Venderlo, o cualquier otro uso comercial, necesita una licencia aparte mía: abre una issue aquí en GitHub o envíame un mensaje privado en ESOUI.

## Disclaimer

This Add-on is not created by, affiliated with or sponsored by ZeniMax Media Inc. or its affiliates. The Elder Scrolls® and related logos are registered trademarks or trademarks of ZeniMax Media Inc. in the United States and/or other countries. All rights reserved.
