# OriGame

OriGame es una aplicación móvil Android desarrollada con Flutter y Dart para
aprender origami mediante tutoriales paso a paso. Su objetivo es ofrecer una
actividad creativa y sencilla que se pueda disfrutar sin depender continuamente
de las redes sociales.

## Funcionalidades principales

- Registro, inicio y cierre de sesión con Firebase Authentication.
- Configuración inicial de metas y selección de intereses.
- Catálogo de tutoriales leído desde la colección 'tutorials' de Cloud Firestore.
- Búsqueda y filtros por categoría o dificultad.
- Tutoriales con descripción, materiales, instrucciones e imágenes.
- Secciones de guardados, ruta de aprendizaje y logros.
- Descarga de tutoriales para consultarlos sin conexión. Los datos se guardan
  como JSON en el almacenamiento de documentos de la aplicación.
- Imágenes de catálogo incluidas en 'assets/images/tutorials/'; también se
  admiten URLs de imagen en los datos del tutorial.
- Temas claro y oscuro.

## Requisitos

- Flutter SDK compatible con Dart '>=3.3.0 <4.0.0'.
- Android Studio o Android SDK configurado y un emulador o dispositivo Android.
- Acceso al proyecto Firebase 'origame-84934' para las funciones en línea.

## Ejecutar la aplicación

Desde la raíz del repositorio:

```bash
flutter pub get
flutter run
```

La configuración incluida apunta a Android. Para conectar otro proyecto
Firebase, actualiza la configuración de FlutterFire en
'lib/firebase_options.dart' y el archivo de configuración Android
'android/app/google-services.json'.

### Configuración de Firebase

La aplicación utiliza Firebase Authentication y Cloud Firestore. Para que las
funciones en línea trabajen correctamente:

1. Configura Firebase Authentication con el proveedor de correo y contraseña.
2. Crea la base de datos de Cloud Firestore.
3. Publica las reglas incluidas en 'firestore.rules':

   ```bash
   firebase deploy --only firestore:rules --project origame-84934
   ```

4. Añade documentos del catálogo a la colección 'tutorials' (ver la sección
   siguiente).

La app lee el catálogo desde Firestore y las reglas permiten esa lectura a
usuarios autenticados. Las escrituras del catálogo no se hacen desde la app.
Los perfiles se almacenan en 'users/{uid}'. Las reglas limitan su lectura y
actualización al usuario autenticado correspondiente.

## Datos iniciales del catálogo

### Script de carga inicial

En el repositorio actual **no hay un script de carga inicial de categorías** ni
una colección separada de categorías. No se puede indicar un comando de
ejecución fiable hasta que el script se añada al proyecto o se especifique su
ubicación. La aplicación obtiene sus tutoriales de 'tutorials' y cada
documento contiene el valor de categoría como un campo 'category'.

Como alternativa, se pueden crear los documentos desde Firebase Console:

1. Abre Cloud Firestore en el proyecto 'origame-84934'.
2. Crea la colección 'tutorials'.
3. Crea un documento por tutorial, usando un identificador estable como ID del
   documento.
4. Completa los campos que consume el modelo de la aplicación.

Los documentos deben incluir 'title', 'category', 'difficulty', 'duration',
'description', 'supplies' (lista de textos), 'steps' (lista de textos), 'color'
(entero ARGB) e 'iconName' (nombre de icono reconocido por la app).
'interestIds', 'imageUrl', 'storagePath' y 'stepImageUrls' también son campos
admitidos. Las categorías y dificultades deben coincidir con los valores que se
quieran mostrar y filtrar en la interfaz.

Si se incorpora un script, documenta aquí su ruta, los requisitos para
ejecutarlo, cómo se autentica contra Firebase y su comando exacto. No incluyas
credenciales de servicio ni claves privadas en el repositorio.

### Imágenes

Las imágenes locales del catálogo están en 'assets/images/tutorials/' y esa
carpeta está declarada en 'pubspec.yaml'. El modelo puede resolver una imagen
mediante 'imageAsset', 'storagePath' o el ID del documento; si se utiliza un
nombre o extensión que no coincida con el archivo local, especifica
'imageAsset' correctamente. 'imageUrl' permite usar una imagen accesible por
URL. Firebase Storage no es necesario para las imágenes que se incluyen como
assets en la aplicación.

## Estructura del proyecto

```text
.
├── android/                 # Proyecto nativo y configuración de Android
├── assets/images/           # Logo e imágenes incluidas en la app
├── lib/
│   ├── data/                # Opciones de metas e intereses
│   ├── models/              # Modelo y conversión de datos de tutorial
│   ├── screens/             # Pantallas y navegación principal
│   ├── services/            # Firebase, perfiles y almacenamiento offline
│   ├── theme/               # Colores, temas y utilidades de diseño
│   ├── widgets/             # Componentes reutilizables
│   ├── firebase_options.dart
│   └── main.dart            # Inicialización de Firebase y punto de entrada
├── test/                    # Pruebas automatizadas y datos de prueba
├── firebase.json            # Configuración de Firebase CLI
├── firestore.rules          # Reglas de seguridad de Cloud Firestore
├── pubspec.yaml             # Dependencias y recursos Flutter
└── pubspec.lock             # Versiones resueltas de dependencias
```

## Pruebas

Ejecuta todas las pruebas automatizadas con:

```bash
flutter test
```

## Tecnologías

- Flutter y Dart.
- Material 3.
- Firebase Authentication.
- Cloud Firestore.
- JSON y almacenamiento local para tutoriales descargados.
