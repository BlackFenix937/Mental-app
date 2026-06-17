# Mental-App

Aplicación móvil desarrollada en Flutter para el monitoreo del bienestar emocional, la detección de situaciones de riesgo y el acceso a recursos de apoyo psicológico.

La plataforma incorpora herramientas de evaluación, un violentómetro digital, gestión de citas, contacto con profesionales de la salud mental y un sistema de emergencia orientado a brindar atención rápida en situaciones críticas.

El sistema se apoya en una API desarrollada en PHP y una base de datos MySQL para la gestión y almacenamiento de información.

---

# Arquitectura del Sistema

```text
Usuarios
    │
    ▼
 Mental-App
    │
    ├── Evaluaciones
    ├── Violentómetro
    ├── Gestión de Citas
    ├── Contacto con Psicólogos
    ├── Reportes
    └── Emergencias
            │
            ▼
      API PHP + MySQL
```
---

# Enlace a la API de Mental-App

```bash
https://github.com/BlackFenix937/Api-from-Mental-app-and-web-page
```

---

# Descripción General

Mental-App fue desarrollada como una aplicación enfocada en la prevención, detección y atención de situaciones relacionadas con el bienestar emocional y psicológico.

La aplicación permite:

- Aplicar encuestas de evaluación emocional.
- Registrar información relacionada con el bienestar físico y psicológico.
- Utilizar un violentómetro digital para identificar señales de violencia.
- Gestionar citas de atención.
- Contactar con profesionales de la salud mental.
- Generar reportes.
- Acceder rápidamente a funciones de emergencia.
- Consultar calendarios y actividades programadas.

---

# Tecnologías Utilizadas

## Aplicación Móvil

- Flutter
- Dart

## Backend

- PHP
- API REST

## Base de Datos

- MySQL

## Librerías Principales

- HTTP
- Google Fonts
- Geolocator
- Permission Handler
- Shared Preferences
- URL Launcher
- Table Calendar

---

# Requisitos Previos

Antes de ejecutar el proyecto asegúrate de contar con:

- Flutter SDK
- Dart SDK
- Android Studio o Visual Studio Code
- Android SDK

# Instalación de Flutter
Si aún no tienes Flutter instalado, puedes seguir la guía oficial:

Documentación oficial de Flutter:
https://docs.flutter.dev/get-started/install

Documentación proporcionada por el creador de la aplicación móvil https://drive.google.com/file/d/15leTLxrhI4YgJz92f566vcDXu7Y1QJyi/view?usp=sharing

---

Verificar instalación:

```bash
flutter doctor
```

---

# Clonar el Proyecto

```bash
git clone https://github.com/BlackFenix937/Mental-app.git
```

Ingresar al directorio:

```bash
cd Mental-app
```

---

# Instalar Dependencias

```bash
flutter pub get
```

---

# Ejecutar el Proyecto

Verificar dispositivos disponibles:

```bash
flutter devices
```

Ejecutar aplicación:

```bash
flutter run
```

---

# Compilar APK

Generar APK

```bash
flutter build apk
```

La APK se generará en:

```text
build/app/outputs/flutter-apk/
```

---

# Plataformas Compatibles

- Android
- iOS
- Windows
- Linux
- macOS
- Web

---

# Estructura del Proyecto

```text
Mental-app/
│
├── android/
├── assets/
├── ios/
├── lib/
├── linux/
├── macos/
├── test/
├── web/
├── windows/
│
├── pubspec.yaml
├── pubspec.lock
├── analysis_options.yaml
└── README.md
```

---

# Módulos Principales

```text
lib/
│
├── main.dart
│
├── HomeScreen.dart
├── PerfilScreen.dart
├── EmergencyScreen.dart
│
├── calenScreen.dart
├── citaScreen.dart
├── statCita.dart
│
├── qrScreen.dart
├── reporSuces.dart
│
├── creaUser.dart
├── userNumbers.dart
│
├── encuesta1.dart
├── encuesta2.dart
├── encuesta3.dart
│
├── encuestas/
│
├── bienestar_Rel/
│   └── encuesDigPar.dart
│
├── salud_Fis/
│   ├── encDiagSalFis.dart
│   └── encViolFisic.dart
│
├── salud_Psicol/
│   ├── encBienEmoc.dart
│   └── encEstEmoc.dart
│
└── funciones/
```

---

#  Funcionalidades Principales

## Encuestas de Evaluación

La aplicación incorpora distintos instrumentos para recopilar información relacionada con:

- Bienestar emocional.
- Estado psicológico.
- Salud física.
- Relaciones interpersonales.
- Factores asociados a situaciones de riesgo.

---

## Violentómetro Digital

Permite identificar y clasificar conductas relacionadas con distintos niveles de violencia, proporcionando una herramienta de apoyo para la detección temprana de situaciones de riesgo.

---

## Gestión de Citas

Permite:

- Programar citas.
- Consultar citas registradas.
- Visualizar actividades mediante calendario.
- Dar seguimiento a sesiones programadas.

---

## Contacto con Profesionales

La aplicación facilita el acceso a profesionales de la salud mental mediante herramientas de consulta y comunicación.

---

## Reportes

Permite registrar y consultar información relevante para el seguimiento de usuarios y actividades.

---

## Sistema de Emergencia

Incluye un módulo de emergencia diseñado para facilitar el acceso rápido a servicios de apoyo en situaciones críticas.

---

# Servicios Integrados

La aplicación utiliza:

- Geolocalización mediante GPS.
- Comunicación con API PHP.
- Almacenamiento local mediante Shared Preferences.
- Gestión de permisos del dispositivo.
- Apertura de enlaces externos.
- Calendario interactivo.

---

# Objetivo del Proyecto

Mental-App fue desarrollada como una aplicación móvil orientada a la prevención, detección y atención de situaciones de riesgo relacionadas con el bienestar emocional y la violencia.

La aplicación integra herramientas de evaluación mediante encuestas, un violentómetro digital para la identificación de conductas de riesgo, un sistema de contacto con profesionales de la salud mental y un botón de emergencia que facilita la comunicación rápida con servicios de apoyo.

El proyecto fue desarrollado utilizando Flutter para la aplicación móvil, una API en PHP para la gestión de datos y MySQL como sistema de almacenamiento.

---

# Licencia

Proyecto desarrollado con fines académicos, de investigación y desarrollo tecnológico.

---

# Autor

**BlackFenix937** || **Andy de Jesús González Alcázar**

Aplicación móvil desarrollada con Flutter para la prevención, detección y atención de situaciones relacionadas con el bienestar emocional, la violencia y el acceso a recursos de apoyo psicológico.
