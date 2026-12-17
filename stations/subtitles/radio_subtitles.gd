extends Control

@onready var label: Label = %Label

# Keep the received Morse text independent of the display language.
var received_text: String = ""
var distress_pattern := RegEx.new()
var id_pattern := RegEx.new()

# Voice subtitle timing from the supplied word timestamps.
const NUMBER_CUES = [
    [2.08, "ONE", "один"],
    [3.06, "FIVE", "пять"],
    [4.40, "ONE", "один"],
    [5.58, "TWO", "два"],
    [7.86, "ONE", "один"],
    [9.02, "ZERO", "ноль"],
    [10.34, "FOUR", "четыре"],
    [11.50, "TWO", "два"],
]
var number_audio_active: bool = false
var number_position: float = -1.0
var number_en: PackedStringArray = []
var number_ru: PackedStringArray = []


# Each fragment is translated only after it has actually been received.
const RADIO_TEXT = {
    "CURRENTLY DOCKED.": "У причала.",
    "CURRENTLY RECEIVING DISTRESS CALL FROM THIS FREQUENCY.": "На этой частоте сейчас принимается сигнал бедствия.",
    "LAST DISTRESS CALL 17:30. INCIDENT NOT MARKED RESOLVED.": "Последний сигнал бедствия в 17:30. Инцидент не закрыт.",
    "LAST DISTRESS CALL 1 MONTH AGO. INCIDENT  MARKED RESOLVED.": "Последний сигнал бедствия месяц назад. Инцидент закрыт.",
    "HMS VALIANT CURRENTLY IN DISTRESS.": "HMS Valiant терпит бедствие.",
    "PASSWORD ACCEPTED.": "Пароль принят.",
    "CURRENTLY DOCKED: HMS IPHICLES.": "У причала: HMS Iphicles.",
    "END MESSAGE.": "Конец сообщения.",
    "AUTHORISATION REQUIRED.": "Требуется авторизация.",
    "CALLING ALL NAVY PERSONNEL.": "Всем военнослужащим флота.",
    "RRS CERRIDWEN AT D8 WITH ONE SURVIVOR.": "RRS Cerridwen в D8, один выживший.",
    "PERIODIC BROADCAST TO MINIMISE CHANCE THEY FIND ME FIRST.": "Вещаю периодически, чтобы снизить риск, что они найдут меня первыми.",
    "PLEASE, IF THERE IS ANYONE OUT THERE, COME TO B6.": "Пожалуйста, если кто-нибудь слышит, приходите в B6.",
    "RRS FREQUENCY 167.1": "Частота RRS 167.1",
    "RRS FREQUENCY 164.8": "Частота RRS 164.8",
    "INPUT AN ID CODE.": "Введите код ID."
}

func _ready() -> void:
    distress_pattern.compile("^NO RECENT DISTRESS CALLS RECEIVED FROM ([0-9]+[.][0-9]+)$")
    id_pattern.compile("^([0-9]+) IS NOT A RECOGNISED ID CODE$")
    clear()
    RadioManager.station_updated.connect(clear.unbind(1))
    Clock.time_updated.connect(clear)
    LocalizationManager.language_changed.connect(_refresh.unbind(1))

func add_letter(letter: String):
    if letter == "\n":
        clear()
    elif letter != "\\":
        received_text += letter
        _refresh()

func clear():
    number_audio_active = false
    number_position = -1.0
    number_en.clear()
    number_ru.clear()
    received_text = ""
    _refresh()

func _refresh():
    if LocalizationManager.current_language == "ru":
        label.add_theme_font_override("font", ThemeDB.fallback_font)
        label.text = ", ".join(number_ru) if number_audio_active else _translate_received(received_text)
    else:
        label.remove_theme_font_override("font")
        label.text = ", ".join(number_en) if number_audio_active else received_text


# Receive only words completed while tuned in. A backward jump starts a new cycle.
func update_number_audio(position: float) -> void:
    if not number_audio_active:
        number_audio_active = true
        received_text = ""
        number_position = position
        _refresh()
        return

    if position < number_position - 0.1:
        number_en.clear()
        number_ru.clear()
        number_position = -0.001
        _refresh()

    if position <= number_position:
        return

    var changed := false
    for cue in NUMBER_CUES:
        var end_time: float = cue[0]
        if number_position < end_time and end_time <= position:
            number_en.append(cue[1])
            number_ru.append(cue[2])
            changed = true

    number_position = position
    if changed:
        _refresh()


func end_number_audio() -> void:
    if number_audio_active:
        clear()


func _translate_received(source: String) -> String:
    var result := ""
    var remaining := source
    # The original receiver uses an ellipsis when tuning in mid-message.
    if remaining.begins_with("..."):
        result = "..."
        remaining = remaining.substr(3)
    var distress := distress_pattern.search(remaining)
    if distress != null:
        return result + "Недавних сигналов бедствия от " + distress.get_string(1) + " нет"
    var unknown := id_pattern.search(remaining)
    if unknown != null:
        return result + "Неизвестный код ID: " + unknown.get_string(1)
    while not remaining.is_empty():
        if remaining.begins_with(" "):
            result += " "
            remaining = remaining.substr(1)
            continue
        var matched := false
        for key in RADIO_TEXT:
            if remaining.begins_with(key):
                result += RADIO_TEXT[key]
                remaining = remaining.substr(key.length())
                matched = true
                break
        if not matched:
            # A complete phrase at the end of the received buffer does not
            # need to wait for its final punctuation mark.
            for key in RADIO_TEXT:
                if key.ends_with(".") and remaining == key.left(-1):
                    result += RADIO_TEXT[key].trim_suffix(".")
                    remaining = ""
                    matched = true
                    break
        if not matched:
            # Never reveal words that have not yet been received.
            result += remaining
            break
    return result
