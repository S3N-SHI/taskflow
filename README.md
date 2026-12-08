# TaskFlow

Aplicación móvil desarrollada en Flutter para gestionar pendientes académicos con arquitectura MVVM y navegación declarativa.

## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación
1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos
Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas previstas
Lista: tarjetas de tareas y acción para crear.
Detalle: información completa y futuras acciones de editar o eliminar.
Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales
La navegación debe tener textos comprensibles.
Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos
GET /tasks        listar tareas
GET /tasks/:id    consultar detalle
POST /tasks       crear tarea
PATCH /tasks/:id  actualizar tarea
DELETE /tasks/:id eliminar tarea

## API de tareas
* **URL exacta:** `https://jsonplaceholder.typicode.com/todos?userId=2`
* **Parámetro de filtro (`userId`):** Se eligió `userId = 2` para filtrar únicamente las tareas correspondientes al segundo usuario de prueba.
* **Campos recibidos desde el servidor:** `id` (entero), `userId` (entero), `title` (texto) y `completed` (booleano mapeado a `isCompleted`).
* **Valores completados por defecto en TaskFlow:** Como el endpoint no envía descripción ni prioridad, `Task.fromJson` asigna `'Sin descripción (API)'` a `description` y `'Sin prioridad (API)'` a `priority`.
* **Persistencia actual:** Marcar o desmarcar una tarea como completada (`toggleCompleted`) actualiza únicamente la copia en memoria del repositorio; al reiniciar la aplicación, los estados vuelven a cargarse desde el servidor.

## Estados asíncronos (Sesión 8)
* **Carga:** Se observa mediante CircularProgressIndicator mientras finaliza la petición GET a la API.
* **Éxito:** Se renderiza la lista de tareas remotas del usuario 2 con soporte de RefreshIndicator (deslizar hacia abajo) y botón de actualización en la barra superior.
* **Vacío:** Se comprobó cambiando temporalmente userId = 9999 en TaskApiService, mostrando el mensaje 'Todavía no hay tareas para mostrar.' y el botón 'Actualizar'.
* **Error y reintento:** Se provocó desconectando el Wi-Fi/datos del dispositivo móvil y pulsando actualizar; se muestra 'No se pudieron cargar las tareas.' junto al botón 'Reintentar' que recupera la lista al reconectar.

## Estados asíncronos (Sesión 8)
* **Carga:** Se muestra un indicador circular mientras Dio resuelve la petición GET.
* **Éxito:** Se renderiza la lista con soporte para refresco manual (botón superior y gesto Pull-to-refresh).
* **Error y Reintento:** Provocado desactivando los datos móviles y Wi-Fi en el dispositivo y pulsando actualizar; muestra el aviso de fallo y el botón Reintentar recupera la lista al reconectar internet sin reiniciar la app.
* **Vacío:** Provocado cambiando temporalmente userId = 9999 en TaskApiService, donde la API responde 200 OK con lista vacía [] y la app muestra el mensaje correspondiente con el botón Actualizar.

## Formulario de tareas (Sesión 9)
* **Validación:** Form con GlobalKey<FormState> valida que el título no esté vacío y tenga al menos 3 caracteres con mensajes personalizados.
* **Campos:** Título obligatorio, descripción opcional, selector DropdownButtonFormField de prioridad (Alta, Media, Baja) y selector opcional de fecha límite mediante showDatePicker.
* **Flujo de retorno:** Al guardar, context.pop(draft) devuelve el borrador TaskDraft a la pantalla de lista y muestra confirmación en SnackBar; Cancelar regresa sin emitir mensaje.

## Operaciones CRUD (Sesión 10)
* **POST (/todos):** Crea nuevas tareas enviando el cuerpo JSON y las añade al listado tras recibir confirmación HTTP.
* **PATCH (/todos/:id):** Actualiza el título de una tarea existente desde la pantalla de detalle.
* **DELETE (/todos/:id):** Elimina la tarea tras confirmar en un AlertDialog.
* **Persistencia simulada:** JSONPlaceholder responde con éxito a POST, PATCH y DELETE, pero no persiste los cambios en su base de datos; al recargar o reiniciar la app, los datos vuelven a su estado original.

## Manejo de errores y resiliencia (Sesión 11)
* **Excepción de dominio (TaskFailure):** Traduce DioException y FormatException en mensajes comprensibles (Revisa tu conexión a internet., El servidor tardó demasiado., La API respondió con HTTP 404.) ocultando detalles técnicos en consola.
* **Prevención de envíos duplicados (isSaving):** Deshabilita los botones de creación, edición y eliminación mientras una solicitud HTTP está en curso y restaura su estado en inally.
* **Recuperación:** El usuario puede reintentar la carga desde el botón Reintentar sin dejar la pantalla bloqueada.

## Pruebas automatizadas (Sesión 12)
* **Modelo (	est/task_model_test.dart):** Verifica el mapeo de Task.fromJson y los valores por defecto en campos ausentes.
* **Repositorio simulado (	est/fake_task_repository.dart):** Implementación en memoria de TaskRepository que permite probar escenarios deterministas sin conexión a internet.
* **ViewModel (	est/tasks_view_model_test.dart):** Comprueba los estados de lista vacía y captura de errores de dominio (TaskFailure).
* **Widgets (	est/task_widgets_test.dart):** Valida que el formulario exija un título obligatorio y que la lista renderice los estados vacío y de error con opción de reintento.

## Preferencias locales (Sesión 13)
* **Almacenamiento clave-valor (shared_preferences):** UserPreferences usa SharedPreferencesAsync con la clave user_name para guardar y recuperar el nombre mostrado del usuario.
* **Alcance de seguridad:** Se trata exclusivamente de una preferencia local de interfaz y no de una sesión autenticada ni un token de seguridad.

## Búsqueda, filtros y accesibilidad (Sesión 14)
* **Lista derivada (isibleTasks):** Filtra por coincidencia de texto en el título (sin distinguir mayúsculas) y por estado pendiente (onlyPending) sin alterar la lista original _tasks.
* **Controles dedicados (TaskSearchControls):** Conserva el texto de búsqueda con TextEditingController y limpia tanto el campo como los filtros mediante Limpiar filtros.
* **Accesibilidad:** Todos los botones de icono incluyen 	ooltip, los iconos de estado cuentan con semanticLabel y el estado se comunica también mediante texto explícito.
