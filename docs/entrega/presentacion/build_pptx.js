// Monta Trazo_Presentacion.pptx con las diapositivas renderizadas (slides/*.png),
// las notas del orador y el vídeo de demostración en la diapositiva 5.
// Uso: NODE_PATH=<carpeta con pptxgenjs>/node_modules node build_pptx.js
const fs = require('fs');
const path = require('path');
const pptxgen = require('pptxgenjs');

const dir = __dirname;
const video = path.join(dir, '..', 'Trazo_Demo.mp4');

const notes = [
  // 1
  `Buenos días. Soy Xueqi Huang y os presento Trazo, una app para entrenadores personales de tenis que traza el progreso de cada alumno. El nombre viene de «trazar»: definir el camino que va a seguir cada alumno. (30 s)`,
  // 2
  `Un entrenador con varios alumnos tiene la agenda en el móvil, las notas en papel o en mensajes y el resto en la memoria. Al empezar una clase no siempre recuerda qué trabajó la última vez ni qué quedó pendiente, y la evolución del alumno no queda registrada. (40 s)`,
  // 3
  `Trazo relaciona cada clase del calendario con la ficha del alumno y con un registro breve del entrenamiento. La pieza central es la tarjeta «La última vez»: la única tarjeta oscura de la app, con las áreas trabajadas, las valoraciones y la tarea «Para hoy». El ciclo de uso es planificar, preparar, entrenar y registrar. (40 s)`,
  // 4
  `La identidad: el símbolo es una T dibujada con un solo gesto; el punto lima es la próxima sesión. Verde profundo para la seriedad, lima para la acción principal, arcilla para los avisos, como la tierra batida. Tipografías Barlow Condensed y Barlow, incluidas en la app. Todo el tema está en un único ThemeData. Pensada para la pista: alto contraste, una mano y registrar con toques. (30 s)`,
  // 5
  `Ahora os enseño la app funcionando (vídeo de unos 3 minutos). Mientras se reproduce comento: calendario de la semana; abrir la sesión de Marta y ver «La última vez»; registrar el entrenamiento en menos de un minuto; enviar el resumen al alumno; programar una sesión viendo la agenda y las horas libres; alumnos y foto; perfil, cambio de idioma y recordatorios. Si el vídeo falla, recorro las capturas de la diapositiva siguiente. (3 min)`,
  // 6
  `En total hay trece funcionalidades repartidas en diez pantallas. Las nueve primeras estaban en el análisis; las cuatro en arcilla las añadí durante el desarrollo: recordatorios, foto del alumno, el resumen para el alumno y las fotos y vídeos del registro. (30 s)`,
  // 7
  `Un repaso rápido a las pantallas principales: calendario, detalle de sesión, registro, lista de alumnos, ficha y perfil. Todas comparten los mismos componentes y estados de carga, error y lista vacía. (20 s)`,
  // 8
  `Cinco mejoras más allá del análisis. Al crear una sesión se ve la agenda del día y las horas libres. Cada alumno puede tener foto, guardada en un bucket privado de Supabase Storage. El registro se convierte en un mensaje que el entrenador revisa y envía por WhatsApp o correo. Los recordatorios avisan antes de cada clase con lo que toca trabajar. Y el registro admite hasta cuatro fotos y un vídeo de treinta segundos; para que el almacenamiento no crezca, la app reduce las fotos y rechaza archivos de más de 20 MB, y el servidor aplica el mismo límite. (50 s)`,
  // 9
  `La app se conecta a un único servidor externo, Supabase, con llamadas REST y un token JWT, sin usar su SDK: quería entender cada petición. Dentro de la app separo pantallas, providers para el estado y servicios para la API. Las reglas importantes también están en el servidor: seguridad por filas, una restricción que impide sesiones solapadas y una función que guarda el registro y completa la sesión en una transacción. (45 s)`,
  // 10
  `Para asegurar la calidad: 45 pruebas automáticas de modelos, servicios, horas libres, recordatorios, texto del resumen, límites de archivos y widgets; una prueba de integración que recorre la app completa en español e inglés; un servidor local que imita a Supabase; y flutter analyze sin avisos. (30 s)`,
  // 11
  `Respecto al análisis cambié o añadí seis cosas, siempre pensando en el uso real en la pista. Las diez pantallas, las reglas y los endpoints del análisis se mantienen. (30 s)`,
  // 12
  `Trazo nace con el tenis para validar la idea con un alcance realizable. Como las áreas de trabajo ya son datos, se puede extender a otros deportes de raqueta, después a otros deportes individuales y a la preparación física sin rediseñar la app. Otras mejoras: gráficos de evolución, uso sin conexión, informes en PDF y más idiomas. (30 s)`,
  // 13
  `Lo que más he aprendido es a diseñar pensando en el entrenador en la pista, no solo en que el código funcione. Gracias. ¿Preguntas? Posibles preguntas: por qué Supabase y no Firebase (datos relacionados y reglas en la base de datos); cómo gestiono el estado (provider por área y servicios separados); qué pasa sin conexión (la sesión se mantiene y los recordatorios programados siguen funcionando); qué fue lo más difícil (fechas y zonas horarias, y las reglas de seguridad). (30 s + preguntas)`,
];

(async () => {
  const pres = new pptxgen();
  pres.layout = 'LAYOUT_16x9'; // 10 x 5.625 in
  pres.author = 'Xueqi Huang';
  pres.title = 'Trazo · Presentación del proyecto final';

  notes.forEach((note, i) => {
    const n = String(i + 1).padStart(2, '0');
    const slide = pres.addSlide();
    slide.background = { path: path.join(dir, 'slides', `slide-${n}.png`) };
    if (i === 4 && fs.existsSync(video)) {
      // Hueco del vídeo en la diapositiva 5: x 1240, y 30, 470 x 1020 px sobre 1920 x 1080
      const px = 10 / 1920;
      const h = 1020 * px, w = h * (1206 / 2622);
      slide.addMedia({
        type: 'video',
        path: video,
        cover: 'data:image/png;base64,' + fs.readFileSync(path.join(dir, 'video_cover.png')).toString('base64'),
        x: (1240 + 235) * px - w / 2, y: 30 * px, w, h,
      });
    }
    slide.addNotes(note);
  });

  const out = path.join(dir, '..', 'Trazo_Presentacion_XueqiHuang.pptx');
  await pres.writeFile({ fileName: out });
  console.log('OK', out);
})();
