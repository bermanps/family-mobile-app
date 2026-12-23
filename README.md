# AILN Familias — CD-269 y CD-270

Aplicación Flutter para Android. Primer ingreso de madres, padres y cuidadores, con un plan de ejemplo según su prioridad. Guarda las respuestas y la etapa del recorrido en el dispositivo y funciona sin conexión. El CD-270 incluye formulario de registro simulado, código de verificación de ejemplo e Inicio personalizado. No se crean cuentas reales, no se envían correos y no se guardan credenciales.

## Requisitos

- Flutter estable 3.50.3 / Dart 3.14.3.
- Android Studio, Android SDK Platform 36, Build Tools 36.0.0 y NDK 28.2.13676358.
- Java incluido en Android Studio y un emulador o teléfono Android con depuración USB.

## Ejecutar

```sh
flutter doctor
flutter pub get
flutter devices
flutter run
```

## Instalar un APK de prueba

```sh
flutter build apk --debug
flutter install --debug -d <id-dispositivo>
```

El archivo resultante está en `build/app/outputs/flutter-apk/app-debug.apk`. También se puede transferir directamente a un Android de prueba e instalarlo siguiendo las indicaciones del sistema. Después de instalarlo, abrir **AILN Familias** desde su ícono. Las respuestas se conservan al cerrar y reabrir la app.

## Verificación

```sh
flutter analyze
flutter test
```

Probar las cinco prioridades, omitir las tres preguntas, volver atrás, cerrar y abrir, validar el formulario, corregir el correo y probar el código incorrecto y el código de ejemplo 123456 y repetir con tamaño de texto grande y teclado abierto. En Android activar modo avión y comprobar el recorrido desde el ícono.

El contenido, la recomendación y los pictogramas son ejemplos de la propuesta visual aprobada. No hay cuentas reales ni servicios de backend en esta etapa.
