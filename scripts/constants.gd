class_name Constants

## Shared constants for Angelix menu and lesson flow

enum Page {
	HOME,
	CLASSES,
	SUBJECTS,
	MEDIUM,
	UNITS,
	TOPICS,
	COMING_SOON
}

const CLASSES = [
	{"id": "grade9", "title": "9th Class", "subtitle": "Build your foundations"},
]

const SUBJECTS_BY_CLASS = {
	"grade9": [
		{"id": "math", "title": "Mathematics", "subtitle": "13 units 2 lessons ready"},
	]
}

const SUBJECT_MEDIA_BY_CLASS = {
	"grade9": {
		"math": ["English", "Urdu"]
	}
}

const UNITS = [
	{"id": "math.u01", "title": "Unit 1", "subtitle": "Real Numbers"},
]

const LESSON_TOPICS = [
	{"id": "math.u01.rational-numbers", "title": "Rational Numbers", "subtitle": "10-minute 3D adventure"},
	{"id": "math.u01.real-numbers.rational-irrational-combination", "title": "Rational & Irrational Combo", "subtitle": "Presentation lesson"},
]

const RATIONAL_NUMBERS_TOPIC = "math.u01.rational-numbers"
const RATIONAL_NUMBERS_SCENE = "res://scenes/rational_numbers_3d.tscn"
const PRESENTATION_SCENE = "res://scenes/lesson_presentation.tscn"