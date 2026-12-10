# TaskFlow

Aplicación móvil desarrollada en Flutter para gestionar tareas personales y académicas de forma ágil. Está dirigida a estudiantes y usuarios que necesitan organizar pendientes por prioridad, filtrar actividades rápidamente y consultar el estado de cada tarea desde un teléfono o emulador Android.

## Requisitos
* **Flutter SDK:** 3.x o superior (con Dart SDK incluido).
* **Android SDK:** API 29 o superior (probado en dispositivo físico Huawei STK-LX3 / Android 10) o emulador Android.
* **Conexión a internet:** Requerida para consultar y simular operaciones contra la API remota de práctica.

## Instalación y ejecución
1. Clona el repositorio: `git clone https://github.com/S3N-SHI/taskflow.git` y entra con `cd taskflow`.
2. Descarga dependencias: `flutter pub get`
3. Ejecuta la aplicación: `flutter run`

## Arquitectura
`View (Screens / Widgets) -> ViewModel (TasksViewModel) -> Repository (TaskRepository) -> TaskApiService (Dio) -> API`

* `lib/main.dart` y `lib/app/taskflow_app.dart`: Inyección con `Provider` y rutas con `GoRouter` (`/`, `/new`, `/settings`, `/task/:id`).
* `lib/core/`: Tema (`app_theme.dart`), excepciones de dominio (`task_failure.dart`) y preferencias locales (`user_preferences.dart`, `settings_screen.dart`).
* `lib/features/tasks/`: Modelo (`domain/task.dart`), cliente HTTP (`data/task_api_service.dart`), repositorios (`remote_task_repository.dart`, `local_task_repository.dart`), estado (`tasks_view_model.dart`) y vistas (`task_list_screen.dart`, `task_search_controls.dart`, `task_form_screen.dart`, `task_detail_screen.dart`).

## API y limitaciones
* **URL base:** `https://jsonplaceholder.typicode.com`
* **Endpoints:** `GET /todos?userId=2`, `POST /todos`, `PATCH /todos/{id}`, `DELETE /todos/{id}`.
* **Persistencia simulada:** JSONPlaceholder devuelve respuestas válidas (`200`, `201`), pero **no guarda cambios de forma permanente en su servidor**; al recargar desde la API o reiniciar la app, las tareas vuelven al estado original.
* **Campos y preferencias locales:** `description` y `priority` se manejan localmente en el cliente, y `user_name` en `/settings` se guarda con `shared_preferences` sin constituir una sesión autenticada ni almacenar tokens.

## Pruebas y calidad
Comandos de verificación: `dart format lib test`, `flutter analyze` y `flutter test` (pruebas aisladas de red en `test/` mediante `FakeTaskRepository` y `FakeUserPreferences`).

## Lista de verificación funcional
* [x] La app inicia y consulta la API
* [x] Lista y detalle muestran la tarea correcta
* [x] Crear, editar y eliminar muestran éxito o error
* [x] Reintentar recupera una carga fallida
* [x] Filtros y preferencias funcionan
* [x] `flutter analyze` y `flutter test` terminan bien

## Capturas
* **Lista y filtros:** Encabezado personalizado (`Mis tareas · <Nombre>`), búsqueda insensible a mayúsculas, filtro *Solo pendientes* y botón *Limpiar filtros*.
* **Detalle y CRUD:** Edición de título con diálogo, cambio de estado y eliminación con confirmación.
* **Manejo de errores:** Mensajes diferenciados de red y HTTP (`404`) con recuperación mediante *Reintentar*.
