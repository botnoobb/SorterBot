extends Control

const EDITOR_LAYOUT_PATH := "user://editor_layout.cfg"
const EDITOR_LAYOUT_SECTION := "editor"
const EDITOR_WIDTH_KEY := "width"
const EDITOR_ON_LEFT_KEY := "on_left"
const EDITOR_TEXT_SIZE_KEY := "text_size"
const TEXT_SIZE_STEP := 2
const KEYBOARD_RESIZE_STEP := 24
const FIELD_OVERLAY_MARGIN := 16.0
const DIVIDER_LINE_COLOR := Color("#243953")
const DIVIDER_HANDLE_COLOR := Color("#537da9")
const DIVIDER_HANDLE_HOVER_COLOR := Color("#82b4e8")
const DIVIDER_HANDLE_SIZE := Vector2(2, 20)
const REFERENCE_MAX_WIDTH := 320.0
const REFERENCE_HEIGHT_RATIO := 0.4
const LESSON_REFERENCE_GAP := 16.0
const LESSON_MAX_WIDTH := 380.0
const FIRST_ORDER_COLOR := "orange"
const SECOND_ORDER_COLOR := "blue"
const ORDER_TARGET := 3
const SECOND_ORDER_LESSON := (
		"Как обновить программу\n\n"
		+ "Найдите выбор зоны по цвету в своей программе. Сверьте маршруты с правилами "
		+ "второго заказа, обновите их и проверьте доставку обоих цветов.\n\n"
		+ "Если выбор зоны вынесен в функцию, начните с неё. Если маршруты заданы прямо "
		+ "в ветвях условия, поправьте их там."
)
# Габариты проекции рамы, конвейеров и робота с коробкой.
const FIELD_PROJECTION_SIZE := Vector2(10.1, 6.06)
const FIELD_PROJECTION_CENTER_OFFSET := Vector2(-0.51, 0.64)
const FIELD_FRAME_MARGIN := 8.0
const FIELD_MAX_ZOOM := 2.0
const FIELD_ZOOM_STEP := 1.125
const MOVEMENT_REFERENCE := (
		"Движение\n\nmove(направление) перемещает робота на одну клетку. "
		+ 'Направления: "up", "down", "left", "right".\n\n'
		+ 'Пример:\nmove("up")'
)
const CARGO_REFERENCE := (
		"Работа с коробкой\n\ngrab() берёт коробку на клетке выдачи. "
		+ "put() отправляет её по выходному конвейеру в зоне доставки.\n\n"
		+ 'Пример со старта:\nmove("up")\nmove("up")\nmove("up")\nmove("left")\ngrab()\n'
		+ 'move("right")\nmove("right")\nmove("right")\nmove("right")\n'
		+ 'move("down")\nmove("down")\nput()\n\n'
		+ 'Пример доставляет коробку {upper}. Для коробки {lower} добавьте '
		+ 'move("down") перед put().'
)
const OUTPUT_REFERENCE := (
		"Переменные и вывод\n\nprint() выводит текст. "
		+ "Пишите текст в кавычках, а имя переменной без них.\n\n"
		+ 'Пример:\nprint("Готово")\n\n'
		+ 'Цвет коробки можно вывести напрямую:\nprint(get_box_color())\n\n'
		+ "Переменные\n\nСохраните цвет коробки под именем color, чтобы использовать его позже. "
		+ "saved = color копирует текущее значение. Новое присваивание меняет color, "
		+ "а saved хранит прежнюю строку. Цвет самой коробки при этом не меняется.\n\n"
		+ 'color = get_box_color()\nsaved = color\ncolor = "blue"\nprint(saved)\nprint(color)\n\n'
		+ "Как читать ошибки\n\n"
		+ "Если в выводе указан номер строки, нажмите на него, чтобы перейти к коду. "
		+ "При доставке в чужую зону игра подскажет нужную. Сверьте маршрут с подсказкой "
		+ "и запустите исправленную программу."
)
const CONDITIONS_REFERENCE := (
		"Условия\n\nДоставьте коробку в зону её цвета. "
		+ 'if сравнивает color с "{upper}". Если значения совпадают, выполнится первый блок. '
		+ "Иначе робот выполнит команды под else. Команды внутри ветвей пишутся с отступом.\n\n"
		+ 'color = get_box_color()\nmove("up")\nmove("up")\nmove("up")\nmove("left")\ngrab()\n'
		+ 'move("right")\nmove("right")\nmove("right")\nmove("right")\nmove("down")\nmove("down")\n'
		+ 'if color == "{upper}":\n    put()\nelse:\n    move("down")\n    put()\n\n'
		+ "Попробуйте обе коробки. В режиме «Шаг» строка if подсветится отдельно "
		+ "перед первой командой выбранной ветви."
)
const WHILE_REFERENCE := (
		"Цикл while\n\nЦикл повторяет доставку и возвращает робота на выдачу. "
		+ "Запустите его со стартовой клетки. Когда заказ выполнен, нажмите «Стоп». "
		+ "Перед новым запуском верните робота на старт кнопкой «Начать текущий груз заново».\n\n"
		+ 'move("up")\nmove("up")\nmove("up")\nmove("left")\n'
		+ 'while True:\n    color = get_box_color()\n    grab()\n'
		+ '    move("right")\n    move("right")\n    move("right")\n    move("right")\n'
		+ '    move("down")\n    move("down")\n    if color == "{upper}":\n'
		+ '        put()\n    else:\n        move("down")\n        put()\n'
		+ '        move("up")\n    move("up")\n    move("up")\n'
		+ '    move("left")\n    move("left")\n    move("left")\n    move("left")\n\n'
		+ 'Условие проверяется перед каждым повтором. Сравнение вроде state == "repeat" '
		+ "позволяет выйти из цикла, когда значение изменится.\n\n"
		+ "Попробуйте while True с командой pass внутри. Робот не двигается, "
		+ "но «Стоп» всё равно завершает выполнение."
)

const FUNCTIONS_REFERENCE := (
		"Функции\n\nДоставьте две коробки одним запуском. Вынесите повторяющийся маршрут "
		+ "в функцию deliver. Строка def задаёт имя, а инструкции с отступом образуют тело. "
		+ "Каждый вызов deliver() выполняет тело заново.\n\n"
		+ "def deliver():\n    color = get_box_color()\n    grab()\n"
		+ '    move("right")\n    move("right")\n    move("right")\n    move("right")\n'
		+ '    move("down")\n    move("down")\n    if color == "{upper}":\n'
		+ '        put()\n    else:\n        move("down")\n        put()\n'
		+ '        move("up")\n    move("up")\n    move("up")\n'
		+ '    move("left")\n    move("left")\n    move("left")\n    move("left")\n\n'
		+ 'move("up")\nmove("up")\nmove("up")\nmove("left")\ndeliver()\ndeliver()\n\n'
		+ "Попробуйте режим «Шаг». После подсветки deliver() следующий шаг начнёт тело, "
		+ "а после последней инструкции выполнение продолжится после вызова. "
		+ "Присваивание внутри функции создаёт локальную переменную.\n\n"
		+ "Параметры\n\nНапишите функцию, которая двигает робота в заданном направлении. "
		+ "При каждом вызове параметр direction получает значение переданного аргумента. "
		+ "С исходной клетки робот сначала пойдёт вправо, затем вернётся.\n\n"
		+ 'def travel(direction):\n    move(direction)\n\ntravel("right")\n'
		+ 'direction = "left"\ntravel(direction)\n\n'
		+ "Возвращаемое значение\n\nФункция выбирает назначение по цвету коробки. "
		+ "return завершает функцию и передаёт результат в zone. Пустой return и "
		+ "конец тела возвращают None. Перед примером верните робота на старт кнопкой "
		+ "«Начать текущий груз заново».\n\n"
		+ 'def choose_zone(color):\n    if color == "{upper}":\n        return "{upper}"\n'
		+ '    return "{lower}"\nmove("up")\nmove("up")\nmove("up")\nmove("left")\n'
		+ 'color = get_box_color()\nzone = choose_zone(color)\ngrab()\n'
		+ 'move("right")\nmove("right")\nmove("right")\nmove("right")\nmove("down")\nmove("down")\n'
		+ 'if zone == "{lower}":\n    move("down")\nput()'
)

var _parser := ProgramParser.new()
var _executor := ProgramExecutor.new()
var _cargo_reset_requested: bool = false
var _order_accept_requested: bool = false
var _order_color: String = FIRST_ORDER_COLOR
var _order_deliveries: int = 0
var _field_zoom: float = 1.0
var _field_pan := Vector2.ZERO
var _field_drag_button: MouseButton = MOUSE_BUTTON_NONE
var _field_drag_position := Vector2.ZERO
var _reference_template: String

var _editor_config := ConfigFile.new()
var _editor_on_left: bool = false
var _editor_text_size: int = SettingsPanel.DEFAULT_TEXT_SIZE
var _focus_before_settings: Control

@onready var _editor: ProgramEditor = $Layout/ProgramEditor
@onready var _field: SorterField = $Layout/Field/Viewport/World
@onready var _goal: Label = $Lesson/Content/Goal
@onready var _layout: HSplitContainer = $Layout
@onready var _field_view: Control = $Layout/Field
@onready var _camera: Camera3D = $Layout/Field/Viewport/World/Camera
@onready var _lesson: PanelContainer = $Lesson
@onready var _lesson_details: RichTextLabel = $Lesson/Content/Details
@onready var _lesson_header: HBoxContainer = $Lesson/Content/Header
@onready var _lesson_title: Label = $Lesson/Content/Header/Title
@onready var _lesson_toggle: Button = $Lesson/Content/Header/Toggle
@onready var _order_progress: Label = $Lesson/Content/OrderProgress
@onready var _order_rules: Label = $Lesson/Content/OrderRules
@onready var _accept_order: Button = $Lesson/Content/AcceptOrder
@onready var _reference_panel: Panel = $ReferencePanel
@onready var _reference_toggle: Button = $ReferenceToggle
@onready var _settings_button: Button = $SettingsButton
@onready var _settings: SettingsPanel = $SettingsPanel
@onready var _editor_divider: Control = _layout.get_drag_area_controls()[0]
@onready var _reference_sections: ScrollContainer = $ReferencePanel/Content/Sections
@onready var _reference_detail: VBoxContainer = $ReferencePanel/Content/Detail
@onready var _reference_article: RichTextLabel = $ReferencePanel/Content/Detail/Article
@onready var _robot: SorterRobot = $Layout/Field/Viewport/World/Robot


func _ready() -> void:
	_field.preferred_cargo_color = _order_color
	_field.cargo_delivered.connect(_on_cargo_delivered)
	_accept_order.pressed.connect(_on_accept_order_pressed)
	_update_order_progress()
	_editor.run_requested.connect(_on_run_requested)
	_editor.step_requested.connect(_on_step_requested)
	_editor.stop_requested.connect(_executor.request_stop)
	_editor.cargo_reset_requested.connect(_on_cargo_reset_requested)
	_executor.output_emitted.connect(_editor.append_output)
	_executor.pause_changed.connect(_editor.set_paused)
	_executor.step_started.connect(_editor.highlight_execution_line)

	_editor_divider.focus_mode = Control.FOCUS_ALL
	_editor_divider.tooltip_text = "Ширина редактора (F7, ← / →)"
	_editor_divider.draw.connect(_draw_editor_divider.bind(_editor_divider))
	_editor_divider.mouse_entered.connect(_editor_divider.queue_redraw)
	_editor_divider.mouse_exited.connect(_editor_divider.queue_redraw)
	_editor_divider.focus_entered.connect(_editor_divider.queue_redraw)
	_editor_divider.focus_exited.connect(_editor_divider.queue_redraw)
	_editor_divider.gui_input.connect(_on_editor_divider_input)
	_layout.drag_ended.connect(_save_editor_width, CONNECT_DEFERRED)
	_restore_editor_preferences()

	_settings_button.pressed.connect(_toggle_settings)
	_settings.editor_side_changed.connect(_on_editor_side_changed)
	_settings.text_size_changed.connect(_set_editor_text_size)
	_settings.text_size_step_requested.connect(_step_editor_text_size)
	_settings.text_size_reset_requested.connect(
			_set_editor_text_size.bind(SettingsPanel.DEFAULT_TEXT_SIZE)
	)
	_settings.closed.connect(_restore_settings_focus)

	_reference_toggle.toggled.connect(_toggle_reference)
	var sections: VBoxContainer = _reference_sections.get_node("List")
	sections.get_node("Movement").pressed.connect(_open_reference.bind(MOVEMENT_REFERENCE))
	sections.get_node("Cargo").pressed.connect(_open_reference.bind(CARGO_REFERENCE))
	sections.get_node("Output").pressed.connect(_open_reference.bind(OUTPUT_REFERENCE))
	sections.get_node("Conditions").pressed.connect(_open_reference.bind(CONDITIONS_REFERENCE))
	sections.get_node("While").pressed.connect(_open_reference.bind(WHILE_REFERENCE))
	sections.get_node("Functions").pressed.connect(_open_reference.bind(FUNCTIONS_REFERENCE))
	$ReferencePanel/Content/Detail/Back.pressed.connect(_show_reference_sections)
	_lesson_toggle.toggled.connect(_toggle_lesson)
	_field_view.gui_input.connect(_on_field_gui_input)
	_field_view.item_rect_changed.connect(_resize_overlays, CONNECT_DEFERRED)
	_editor.resized.connect(_resize_overlays, CONNECT_DEFERRED)
	_lesson.minimum_size_changed.connect(_fit_compact_lesson_height)
	_resize_overlays.call_deferred()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_field_drag_button = MOUSE_BUTTON_NONE


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.ctrl_pressed and not key.alt_pressed and not key.meta_pressed:
		if _handle_text_size_shortcut(key):
			get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.alt_pressed or key.meta_pressed or key.ctrl_pressed:
		return
	if key.keycode == KEY_ESCAPE and not key.shift_pressed:
		_toggle_settings()
	elif _settings.visible:
		return
	elif key.keycode == KEY_F7 and not key.shift_pressed:
		_cycle_editor_focus()
	elif not _editor.handle_program_shortcut(key):
		return
	get_viewport().set_input_as_handled()


func _on_field_gui_input(event: InputEvent) -> void:
	if _settings.visible:
		_field_view.accept_event()
		return
	if event is InputEventMouseMotion and _field_drag_button != MOUSE_BUTTON_NONE:
		_field_pan += event.position - _field_drag_position
		_field_drag_position = event.position
		_frame_field()
		_field_view.accept_event()
	elif event is InputEventMouseButton:
		match event.button_index:
			MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
				_handle_field_drag_button(event)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					_zoom_field(event)


func _handle_field_drag_button(event: InputEventMouseButton) -> void:
	if event.pressed and _field_drag_button == MOUSE_BUTTON_NONE:
		if not Rect2(Vector2.ZERO, _field_view.size).has_point(event.position):
			return
		_field_drag_button = event.button_index
		_field_drag_position = event.position
	elif not event.pressed and event.button_index == _field_drag_button:
		_field_drag_button = MOUSE_BUTTON_NONE
	_field_view.accept_event()


func _zoom_field(event: InputEventMouseButton) -> void:
	var direction := 1.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else -1.0
	var wheel_steps: float = event.factor if event.factor > 0.0 else 1.0
	var zoom_multiplier: float = pow(FIELD_ZOOM_STEP, direction * wheel_steps)
	_field_zoom = clampf(_field_zoom * zoom_multiplier, 1.0, FIELD_MAX_ZOOM)
	_frame_field()
	_field_view.accept_event()


func _resize_overlays() -> void:
	var field_left := _field_view.position.x + FIELD_OVERLAY_MARGIN
	var field_width := _field_view.size.x - 2.0 * FIELD_OVERLAY_MARGIN
	_reference_toggle.position.x = field_left
	_reference_panel.position.x = field_left
	_reference_panel.size.x = minf(REFERENCE_MAX_WIDTH, field_width)
	_reference_panel.offset_top = (
			_reference_panel.offset_bottom - floorf(_field_view.size.y * REFERENCE_HEIGHT_RATIO)
	)
	_settings_button.position.x = field_left + field_width - _settings_button.size.x
	_lesson.position.x = field_left
	var available_width := field_width - _settings_button.size.x - FIELD_OVERLAY_MARGIN
	_lesson.size.x = minf(LESSON_MAX_WIDTH, available_width)

	# Подбираем шрифт для самого широкого положения карточки в текущем окне.
	var editor_minimum := ceilf(_editor.get_combined_minimum_size().x)
	var editor_extra := maxf(0.0, _editor.size.x - editor_minimum)
	var widest_card := minf(LESSON_MAX_WIDTH, available_width + editor_extra)
	var text_width := (
			widest_card - _lesson.get_theme_stylebox("panel").get_minimum_size().x
			- _lesson_title.get_theme_stylebox("normal").get_minimum_size().x
			- _lesson_header.get_theme_constant("separation")
			- _lesson_toggle.get_combined_minimum_size().x
	)
	var font := _lesson_title.get_theme_font("font")
	var font_size := _lesson_title.get_theme_default_font_size()
	while font_size > 1:
		var title_size := font.get_string_size(
				_lesson_title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size
		)
		if ceilf(title_size.x) <= text_width:
			break
		font_size -= 1
	_lesson_title.add_theme_font_size_override("font_size", font_size)
	_frame_field.call_deferred()


func _fit_compact_lesson_height() -> void:
	if not _lesson_details.visible:
		_lesson.size.y = _lesson.get_combined_minimum_size().y
		_frame_field()


func _frame_field() -> void:
	var field_rect: Rect2 = _field_view.get_global_rect()
	var lesson_margin: float = _lesson.get_theme_stylebox("panel").get_margin(SIDE_BOTTOM)
	var compact_bottom: Control = _order_progress
	if _accept_order.visible:
		compact_bottom = _accept_order
	elif _order_rules.visible:
		compact_bottom = _order_rules
	var top: float = compact_bottom.get_global_rect().end.y - field_rect.position.y + lesson_margin
	var reference_top: float = field_rect.size.y + _reference_toggle.offset_top
	var reference_right: float = _reference_toggle.get_global_rect().end.x - field_rect.position.x
	var above_reference := Rect2(0, top, field_rect.size.x, reference_top - top)
	var beside_reference := Rect2(
			reference_right, top, field_rect.size.x - reference_right, field_rect.size.y - top
	)

	# Выбираем область, в которой поле будет крупнее.
	var above_scale := _field_units_per_pixel(above_reference.size)
	var beside_scale := _field_units_per_pixel(beside_reference.size)
	var area := above_reference if above_scale <= beside_scale else beside_reference
	var units_per_pixel := minf(above_scale, beside_scale) / _field_zoom

	var offset := area.get_center() - field_rect.size * 0.5 + _field_pan
	_camera.size = field_rect.size.y * units_per_pixel
	# Учитываем конвейер слева и стенку сверху. Центр клеток остаётся опорой зума.
	_camera.h_offset = FIELD_PROJECTION_CENTER_OFFSET.x / _field_zoom - offset.x * units_per_pixel
	_camera.v_offset = FIELD_PROJECTION_CENTER_OFFSET.y / _field_zoom + offset.y * units_per_pixel


func _field_units_per_pixel(area_size: Vector2) -> float:
	var available := (area_size - Vector2.ONE * FIELD_FRAME_MARGIN * 2.0).max(Vector2.ONE)
	return maxf(FIELD_PROJECTION_SIZE.x / available.x, FIELD_PROJECTION_SIZE.y / available.y)


func _toggle_lesson(expanded: bool) -> void:
	_lesson_details.visible = expanded
	_lesson_toggle.text = "⌃" if expanded else "⌄"
	_lesson_toggle.tooltip_text = "Свернуть задание" if expanded else "Развернуть задание"
	if expanded:
		_lesson.set_anchor_and_offset(
				SIDE_BOTTOM, 1.0, _reference_toggle.offset_top - LESSON_REFERENCE_GAP
		)
		_reference_toggle.button_pressed = false
	else:
		_lesson.set_anchor_and_offset(SIDE_BOTTOM, 0.0, _lesson.offset_top)


func _toggle_reference(expanded: bool) -> void:
	_reference_panel.visible = expanded
	_reference_toggle.text = "Справка ▾" if expanded else "Справка ▴"
	if expanded:
		_lesson_toggle.button_pressed = false
		_show_reference_sections()


func _open_reference(article: String) -> void:
	_reference_template = article
	_update_reference_article()
	_reference_sections.hide()
	_reference_detail.show()
	_reference_article.scroll_to_line(0)


func _show_reference_sections() -> void:
	_reference_detail.hide()
	_reference_sections.show()


func _update_reference_article() -> void:
	_reference_article.text = _reference_template.format({
		"upper": _field.get_delivery_color(SorterField.ZONE_CELL),
		"lower": _field.get_delivery_color(SorterField.BLUE_ZONE_CELL),
	})


func _draw_editor_divider(drag_area: Control) -> void:
	var center := (drag_area.size * 0.5).floor()
	drag_area.draw_rect(Rect2(center.x, 0, 1, drag_area.size.y), DIVIDER_LINE_COLOR)
	var handle_position := center - DIVIDER_HANDLE_SIZE * 0.5
	var hovered := get_viewport().gui_get_hovered_control() == drag_area or drag_area.has_focus()
	var handle_color := DIVIDER_HANDLE_HOVER_COLOR if hovered else DIVIDER_HANDLE_COLOR
	drag_area.draw_rect(Rect2(handle_position, DIVIDER_HANDLE_SIZE), handle_color)


func _restore_editor_preferences() -> void:
	_editor_config.load(EDITOR_LAYOUT_PATH)
	var on_left: Variant = _editor_config.get_value(
			EDITOR_LAYOUT_SECTION, EDITOR_ON_LEFT_KEY, false
	)
	if on_left is bool:
		_apply_editor_side(on_left)
	var text_size: Variant = _editor_config.get_value(
			EDITOR_LAYOUT_SECTION, EDITOR_TEXT_SIZE_KEY, SettingsPanel.DEFAULT_TEXT_SIZE
	)
	if text_size is int:
		_editor_text_size = clampi(text_size, SettingsPanel.MIN_TEXT_SIZE, SettingsPanel.MAX_TEXT_SIZE)
	_editor.set_text_size(_editor_text_size)
	_settings.set_values(_editor_on_left, _editor_text_size)
	var width: Variant = _editor_config.get_value(EDITOR_LAYOUT_SECTION, EDITOR_WIDTH_KEY, 0)
	if width is int and width > 0:
		_set_editor_width.call_deferred(width)


func _set_editor_width(width: int) -> void:
	_layout.clamp_split_offset()
	var direction := 1 if _editor_on_left else -1
	var offset: int = _layout.split_offsets[0] + direction * (width - roundi(_editor.size.x))
	_layout.split_offsets = PackedInt32Array([offset])
	_layout.clamp_split_offset()


func _save_editor_width() -> void:
	_save_editor_preference(EDITOR_WIDTH_KEY, roundi(_editor.size.x))


func _save_editor_preference(key: String, value: Variant) -> void:
	_editor_config.set_value(EDITOR_LAYOUT_SECTION, key, value)
	var error := _editor_config.save(EDITOR_LAYOUT_PATH)
	if error != OK:
		push_warning("Не удалось сохранить настройки редактора: %s" % error_string(error))


func _apply_editor_side(on_left: bool) -> void:
	if on_left == _editor_on_left:
		return
	_editor_on_left = on_left
	var offset: int = _layout.split_offsets[0]
	_layout.move_child(_editor, 0 if on_left else 1)
	_layout.split_offsets = PackedInt32Array([-offset])
	_layout.queue_sort()


func _on_editor_side_changed(on_left: bool) -> void:
	if on_left == _editor_on_left:
		return
	_apply_editor_side(on_left)
	_settings.set_values(_editor_on_left, _editor_text_size)
	_save_editor_preference(EDITOR_ON_LEFT_KEY, on_left)


func _toggle_settings() -> void:
	if _settings.visible:
		_settings.close()
	else:
		_focus_before_settings = get_viewport().gui_get_focus_owner()
		_field_drag_button = MOUSE_BUTTON_NONE
		_settings.open()


func _restore_settings_focus() -> void:
	if is_instance_valid(_focus_before_settings) and _focus_before_settings.is_visible_in_tree():
		_focus_before_settings.grab_focus()
	else:
		_editor.get_keyboard_focus_targets()[0].grab_focus()
	_focus_before_settings = null


func _set_editor_text_size(value: int) -> void:
	var size_px := clampi(value, SettingsPanel.MIN_TEXT_SIZE, SettingsPanel.MAX_TEXT_SIZE)
	_settings.set_values(_editor_on_left, size_px)
	if size_px == _editor_text_size:
		return
	_editor_text_size = size_px
	_editor.set_text_size(size_px)
	_save_editor_preference(EDITOR_TEXT_SIZE_KEY, size_px)


func _step_editor_text_size(direction: int) -> void:
	_set_editor_text_size(_editor_text_size + direction * TEXT_SIZE_STEP)


func _handle_text_size_shortcut(key: InputEventKey) -> bool:
	match key.keycode:
		KEY_EQUAL, KEY_PLUS, KEY_KP_ADD:
			_step_editor_text_size(1)
		KEY_MINUS, KEY_KP_SUBTRACT:
			if key.shift_pressed:
				return false
			_step_editor_text_size(-1)
		KEY_0, KEY_KP_0:
			if key.shift_pressed:
				return false
			_set_editor_text_size(SettingsPanel.DEFAULT_TEXT_SIZE)
		_:
			return false
	return true


func _cycle_editor_focus() -> void:
	var targets: Array[Control] = [_editor_divider]
	targets.append_array(_editor.get_keyboard_focus_targets())
	var current := targets.find(get_viewport().gui_get_focus_owner())
	targets[(current + 1) % targets.size()].grab_focus()


func _on_editor_divider_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.ctrl_pressed or key.alt_pressed:
		return
	if key.shift_pressed or key.meta_pressed:
		return
	if key.keycode != KEY_LEFT and key.keycode != KEY_RIGHT:
		return
	var delta := KEYBOARD_RESIZE_STEP if key.keycode == KEY_RIGHT else -KEYBOARD_RESIZE_STEP
	var width := roundi(_editor.size.x) + (delta if _editor_on_left else -delta)
	_editor_divider.accept_event()
	_set_editor_width(width)
	_save_editor_width.call_deferred()


func _on_run_requested(source: String) -> void:
	if _cargo_reset_requested or _order_accept_requested:
		return
	if _executor.is_running:
		if _executor.is_paused:
			_executor.resume()
		else:
			_executor.request_pause()
		return
	_start_program(source)


func _on_step_requested(source: String) -> void:
	if _cargo_reset_requested or _order_accept_requested:
		return
	if _executor.is_running:
		if _executor.is_paused:
			_executor.resume(true)
		return
	_start_program(source, true)


func _on_cargo_delivered(color_name: String) -> void:
	_goal.text = "Коробка доставлена"
	if color_name == _order_color and _order_deliveries < ORDER_TARGET:
		_order_deliveries += 1
		_update_order_progress()


func _update_order_progress() -> void:
	var count := "%d из %d" % [_order_deliveries, ORDER_TARGET]
	var is_second_order := _order_color == SECOND_ORDER_COLOR
	if _order_deliveries == ORDER_TARGET:
		var completed_color := "синих" if is_second_order else "оранжевых"
		_order_progress.text = "Заказ выполнен: %s %s" % [count, completed_color]
		if _order_color == FIRST_ORDER_COLOR:
			_order_rules.text = (
					"Новый заказ на %d синие коробки. Зоны поменяются местами." % ORDER_TARGET
			)
			_order_rules.show()
			_accept_order.show()
	else:
		var color := "синие" if is_second_order else "оранжевые"
		_order_progress.text = "Заказ: %s коробки — %s" % [color, count]


func _on_accept_order_pressed() -> void:
	if not _accept_order.visible or _order_accept_requested:
		return
	_order_accept_requested = true
	_accept_order.disabled = true
	if _executor.is_running:
		_executor.request_stop()
		return
	_accept_next_order()


func _accept_next_order() -> void:
	_field.swap_delivery_zones()
	if _reference_detail.is_visible_in_tree():
		_update_reference_article()
	_order_color = SECOND_ORDER_COLOR
	_field.preferred_cargo_color = _order_color
	_order_deliveries = 0
	_update_order_progress()
	_order_rules.text = "Синие коробки — верхняя зона, оранжевые — нижняя."
	_lesson_details.text = SECOND_ORDER_LESSON + "\n\nПервый урок\n\n" + _lesson_details.text
	_lesson_details.scroll_to_line(0)
	_accept_order.hide()
	_editor.show_message("Заказ принят. Обновите программу и запустите её.")
	_order_accept_requested = false


func _on_cargo_reset_requested() -> void:
	if _cargo_reset_requested:
		return
	_cargo_reset_requested = true
	if _executor.is_running:
		_executor.request_stop()
		return
	_reset_current_cargo()


func _reset_current_cargo() -> void:
	var cargo_reset: bool = _field.reset_current_cargo()
	_editor.clear_execution_line()
	_editor.show_message(
			"Текущий груз возвращён на выдачу." if cargo_reset else "Робот возвращён на старт."
	)
	_cargo_reset_requested = false


func _start_program(source: String, single_step: bool = false) -> void:
	_editor.clear_output()
	var commands: Array[ProgramCommand] = _parser.parse(source)
	if _parser.error != null:
		_editor.show_error(DiagnosticFormatter.format_error(_parser.error), _parser.error.line, _parser.error.column)
		return
	if commands.is_empty():
		_editor.show_message("Введите команду move или print со строковым аргументом.")
		return
	_editor.set_running(true)
	_editor.show_message("Программа выполняется…")
	await _executor.run(
			commands, _robot.move, get_tree(), single_step, _field.perform, _field.get_box_color
	)
	_editor.clear_execution_line()
	_editor.set_running(false)
	if _cargo_reset_requested:
		_reset_current_cargo()
		if not _order_accept_requested:
			return
	if _order_accept_requested:
		_accept_next_order()
		return
	if not _executor.action_error.is_empty():
		_editor.show_action_error(_executor.action_error)
	elif _executor.error != null:
		_editor.show_error(DiagnosticFormatter.format_error(_executor.error), _executor.error.line, _executor.error.column)
	elif _executor.was_stopped:
		_editor.show_message("Программа остановлена.")
	else:
		_editor.show_message("Программа завершена.")
