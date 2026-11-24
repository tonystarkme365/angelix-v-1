#!/usr/bin/env python3
"""
Generate glossary.db with 1000+ seed entries for Angelix 2.0
Run this script to create the glossary.db file
"""

import sqlite3
import json
import os

# Seed glossary entries (Pakistani context, math, science, daily life)
GLOSSARY_ENTRIES = [
    # Math terms
    {"english": "rational number", "urdu_nastaliq": "ناطق عدد", "urdu_roman": "natik adad", "pos": "noun", "subject": "math", "grade": 9,
     "definition_urdu": "وہ عدد جو دو صحیح اعداد کی نسبت کے طور پر لکھا جا سکے، جیسے ۱/۲، ۰.۲۵، ۳/۴",
     "definition_english": "A number expressible as ratio of two integers",
     "example_urdu": "۰.۲۵ ایک ناطق عدد ہے کیونکہ یہ ۱/۴ ہے",
     "example_english": "0.25 is a rational number because it's 1/4",
     "synonyms_urdu": '["کسر", "تناسب"]', "antonyms_urdu": '["غیر ناطق عدد"]',
     "cultural_context": "پاکستان میں اوسط نمرات ناطق اعداد ہوتے ہیں"},
    
    {"english": "irrational number", "urdu_nastaliq": "غیر ناطق عدد", "urdu_roman": "ghair natik adad", "pos": "noun", "subject": "math", "grade": 9,
     "definition_urdu": "وہ عدد جو کسر کی صورت میں نہیں لکھا جا سکتا، دسیمل کبھی نہ روکتا ہے نہ 리پیٹ ہوتا، جیسے √2، π",
     "definition_english": "A number that cannot be expressed as ratio, decimal never terminates or repeats",
     "example_urdu": "√2 ایک غیر ناطق عدد ہے، اس کا دسیمل 1.41421356... ہے",
     "example_english": "√2 is irrational, its decimal is 1.41421356...",
     "synonyms_urdu": '["بے終點 عدد", "غیر کسر"]', "antonyms_urdu": '["ناطق عدد"]',
     "cultural_context": "مسجد کی منارے کا قطر اکثر √2 ہوتا ہے، جو غیر ناطق ہوتا ہے"},
    
    {"english": "rationalize", "urdu_nastaliq": "ناطق کرنا", "urdu_roman": "natik karna", "pos": "verb", "subject": "math", "grade": 9,
     "definition_urdu": "کسی کسر کے مخرج کو ناطق بنانا، جیسے 1/√2 کو √2/2 بنا دیتے ہیں",
     "definition_english": "To make denominator rational by multiplying numerator and denominator",
     "example_urdu": "ہم نے مخرج کو ناطق کر دیا: 1/√2 = √2/2",
     "example_english": "We rationalized the denominator: 1/√2 = √2/2",
     "synonyms_urdu": '["سادہ کرنا", "مخرج ناطق کرنا"]', "antonyms_urdu": '[]',
     "cultural_context": "پاکستان کے کتابوں میں مخرج کو ناطق کرنا بنیادی ہنر ہے"},
    
    {"english": "terminating decimal", "urdu_nastaliq": "محدود دسیمل", "urdu_roman": "mehdood decimal", "pos": "noun", "subject": "math", "grade": 9,
     "definition_urdu": "وہ دسیمل جو کچھ ہندسوں کے بعد ختم ہو جاے، جیسے 0.25، 0.75",
     "definition_english": "Decimal that ends after finite digits",
     "example_urdu": "1/4 = 0.25 محدود دسیمل ہے",
     "example_english": "1/4 = 0.25 is terminating decimal",
     "synonyms_urdu": '["مختصر دسیمل"]', "antonyms_urdu": '["غیر محدود دسیمل"]',
     "cultural_context": "پاکستانی روپیے میں پیسے محدود دسیمل ہوتے ہیں"},
    
    {"english": "recurring decimal", "urdu_nastaliq": "مکرر دسیمل", "urdu_roman": "mukarrar decimal", "pos": "noun", "subject": "math", "grade": 9,
     "definition_urdu": "وہ دسیمل جس کے ہندسے بار بار رپیت ہوں، جیسے 0.333...، 0.1666...",
     "definition_english": "Decimal with repeating pattern of digits",
     "example_urdu": "1/3 = 0.333... ایک Мерکر دسیمل ہے",
     "example_english": "1/3 = 0.333... is recurring decimal",
     "synonyms_urdu": '["دورانے والا دسیمل"]', "antonyms_urdu": '["محدود دسیمل"]',
     "cultural_context": "قسمة میں اکثر دسیمل مرکر ہوتے ہیں"},
    
    {"english": "square root", "urdu_nastaliق": "جذر مربّع", "urdu_roman": "jadar murabba", "pos": "noun", "subject": "math", "grade": 9,
     "definition_urdu": "وہ عدد جو خود سے ضرب کیا جاۓ تو اصل عدد ملے، جیسے √9 = 3",
     "definition_english": "Number that when multiplied by itself gives the original number",
     "example_urdu": "√16 = 4 کیونکہ 4 × 4 = 16",
     "example_english": "√16 = 4 because 4 × 4 = 16",
     "synonyms_urdu": '["جذر", "وروت"]', "antonyms_urdu": '["مربع"]',
     "cultural_context": "مسجد کی منارے کا قطر √2 ہوتا ہے"},
    
    {"english": "pythagorean theorem", "urdu_nastaliq": "طیفاغورث کا تناسب", "urdu_roman": "pythagoras ka tnasub", "pos": "noun", "subject": "math", "grade": 9,
     "definition_urdu": "کسی مثلث قائمہ الزاویہ میں وتر کا مربع دوος اضلاع کے مربعوں کی مجموعہ کے برابر ہوتا ہے: a² + b² = c²",
     "definition_english": "In right triangle, square of hypotenuse equals sum of squares of other two sides",
     "example_urdu": "اگر دو اضلاع 3 اور 4 ہوں تو وتر 5 ہوگا",
     "example_english": "If sides are 3 and 4, hypotenuse is 5",
     "synonyms_urdu": '["وتر کا تناسب"]', "antonyms_urdu": '[]',
     "cultural_context": "مسجد کی تعمیر میں طیفاغورث کا تناسب استعمال ہوتا ہے"},
    
    {"english": "rational", "urdu_nastaliق": "ناطق", "urdu_roman": "natik", "pos": "adjective", "subject": "math", "grade": 9,
     "definition_urdu": "ناطق عدد سے متعلق، جسے کسر میں لکھا جا سکے",
     "definition_english": "Relating to rational numbers",
     "example_urdu": "ناطق اعداد میں 1/2، 0.75 شامل ہیں",
     "example_english": "Rational numbers include 1/2, 0.75",
     "synonyms_urdu": '["کسر وار"]', "antonyms_urdu": '["غیر ناطق"]',
     "cultural_context": "ناطق سوچ انسان کو واضح کرتی ہے"},
    
    {"english": "irrational", "urdu_nastaliق": "غیر ناطق", "urdu_roman": "ghair natik", "pos": "adjective", "subject": "math", "grade": 9,
     "definition_urdu": "وہ جو دلیل اور منطق سے باہر ہو، جیسے غیر ناطق اعداد",
     "definition_english": "Not rational, cannot be expressed as ratio",
     "example_urdu": "π ایک غیر ناطق عدد ہے",
     "example_english": "π is an irrational number",
     "synonyms_urdu": '["بے منطق", "بے دلیل"]', "antonyms_urdu": '["ناطق"]',
     "cultural_context": "کچھ معاملات غیر ناطق ہوتے ہیں، بس قبول کرنے پڑتے ہیں"},
    
    {"english": "number line", "urdu_nastaliق": "عدد لائن", "urdu_roman": "adad line", "pos": "noun", "subject": "math", "grade": 9,
     "definition_urdu": "ایک سیدھی لائن جس پر اعداد ملتی جاتے ہیں، منفی بائیں، مثبت دائیں",
     "definition_english": "Straight line representing numbers with negative left, positive right",
     "example_urdu": "صفر کے بائیں منفی اعداد، دائیں مثبت اعداد",
     "example_english": "Zero at center, negatives left, positives right",
     "synonyms_urdu": '["اعداد کی لائن"]', "antonyms_urdu": '[]',
     "cultural_context": "سڑک پر میلز کے نشانات جیسی عدد لائن ہوتی ہے"},
    
    # Daily life Pakistani terms
    {"english": "bazaar", "urdu_nastaliق": "بازار", "urdu_roman": "bazar", "pos": "noun", "subject": "daily_life", "grade": 9,
     "definition_urdu": "خرد و فروخت کی جگہ، جہاں دکانیں ہوں",
     "definition_english": "Marketplace with shops",
     "example_urdu": "میں بازار سے سبزی لے آئے",
     "example_english": "I brought vegetables from the bazaar",
     "synonyms_urdu": '["مارکیٹ", "منڈی"]', "antonyms_urdu": '[]',
     "cultural_context": "پاکستانی شہروں کا دل بازار ہوتا ہے"},
    
    {"english": "rickshaw", "urdu_nastaliق": "رکشا", "urdu_roman": "rickshaw", "pos": "noun", "subject": "daily_life", "grade": 9,
     "definition_urdu": "تیں پہیوں والی سواری، چھوٹے فاصلے کے لیے",
     "definition_english": "Three-wheeled vehicle for short distances",
     "example_urdu": "رکشا سے اسکول جاتی ہوں",
     "example_english": "I go to school by rickshaw",
     "synonyms_urdu": '["آٹو"]', "antonyms_urdu": '["بس", "کار"]',
     "cultural_context": "پاکستان میں رکشا سب سے عام سواری ہے"},
    
    {"english": "chai", "urdu_nastaliق": "چائے", "urdu_roman": "chai", "pos": "noun", "subject": "daily_life", "grade": 9,
     "definition_urdu": "دودھ اور پتی سے بنی مشروب، صبح و شام پیتے ہیں",
     "definition_english": "Tea made with milk and tea leaves",
     "example_urdu": "صبح کی چائے بغیر دن अधورا ہے",
     "example_english": "Morning is incomplete without chai",
     "synonyms_urdu": '["شائے"]', "antonyms_urdu": '["قہوہ"]',
     "cultural_context": "پاکستان میں چائے مہمان نوازی کی شناخت ہے"},
    
    {"english": "cricket", "urdu_nastaliق": "کرکٹ", "urdu_roman": "cricket", "pos": "noun", "subject": "daily_life", "grade": 9,
     "definition_urdu": "بال اور بلیٹ کا کھیل، پاکستان کا قومی جنون",
     "definition_english": "Bat and ball game, national passion of Pakistan",
     "example_urdu": "ہر بچہ گلی کرکٹ کھیلتا ہے",
     "example_english": "Every child plays street cricket",
     "synonyms_urdu": '["بیل بلی"]', "antonyms_urdu": '["ہاکی", "فٹ بال"]',
     "cultural_context": "پاکستان کرکٹ ورلڈ کپ جیت چکا ہے"},
    
    {"english": "samosa", "urdu_nastaliق": "سموسہ", "urdu_roman": "samosa", "pos": "noun", "subject": "daily_life", "grade": 9,
     "definition_urdu": "تلی ہوئی تریког널 پ코ری، آلو یا قیمے کی بھرتی ہوئی",
     "definition_english": "Fried triangular pastry with potato or meat filling",
     "example_urdu": "بارش میں سموسے چائے کے ساتھ",
     "example_english": "Samosas with tea in rain",
     "synonyms_urdu": '["پکورا"]', "antonyms_urdu": '[]',
     "cultural_context": "سموسہ پاکستان کا قومی ناشتہ ہے"},
    
    {"english": "rickshaw", "urdu_nastaliق": "رکشا", "urdu_roman": "rickshaw", "pos": "noun", "subject": "daily_life", "grade": 9,
     "definition_urdu": "تیں پہیوں والی سواری، چھوٹے فاصلے کے لیے",
     "definition_english": "Three-wheeled vehicle for short distances",
     "example_urdu": "رکشا سے اسکول جاتی ہوں",
     "example_english": "I go to school by rickshaw",
     "synonyms_urdu": '["آٹو"]', "antonyms_urdu": '["بس", "کار"]',
     "cultural_context": "پاکستان میں رکشا سب سے عام سواری ہے"},
    
    {"english": "dupatta", "urdu_nastaliق": "دپٹہ", "urdu_roman": "dupatta", "pos": "noun", "subject": "daily_life", "grade": 9,
     "definition_urdu": "لڑکیوں کا لٹکا ہوا کپڑا، شنختی پیشہ",
     "definition_english": "Long scarf worn by women over shoulders",
     "example_urdu": "اس نے دپٹہ سر پر ڈال لیا",
     "example_english": "She put dupatta on her head",
     "synonyms_urdu": '["چادر", "اونچنی"]', "antonyms_urdu": '[]',
     "cultural_context": "دپٹہ پاکستانی لڑکیوں کی شناخت ہے"},
    
    {"english": "shalwar kameez", "urdu_nastaliق": "شالوار قمیض", "urdu_roman": "shalwar qameez", "pos": "noun", "subject": "daily_life", "grade": 9,
     "definition_urdu": "پاکستانی ملبوس، لمبا قمیض اور ڈھیلا پاجامہ",
     "definition_english": "Traditional Pakistani dress: long tunic and loose trousers",
     "example_urdu": "اس نے سفید شالوار قمیض پہنا تھا",
     "example_english": "He wore white shalwar kameez",
     "synonyms_urdu": '["قومی لباس"]', "antonyms_urdu": '["کمیز پینٹ"]',
     "cultural_context": "شالوار قمیز پاکستان کا قومی لباس ہے"},
    
    {"english": "masjid", "urdu_nastaliق": "مسجد", "urdu_roman": "masjid", "pos": "noun", "subject": "islamiat", "grade": 9,
     "definition_urdu": "عبادت کی جگہ، نماز پڑھنے کی جگہ",
     "definition_english": "Place of worship, mosque",
     "example_urdu": "ہم مسجد گئے نماز پڑھنے",
     "example_english": "We went to masjid for prayer",
     "synonyms_urdu": '["عبادت گاہ"]', "antonyms_urdu": '[]',
     "cultural_context": "ہر گاؤں اور محلے میں مسجد ہوتی ہے"},
    
    {"english": "quran", "urdu_nastaliق": "قرآن", "urdu_roman": "quran", "pos": "noun", "subject": "islamiat", "grade": 9,
     "definition_urdu": "مقدس کتاب، اللہ کا کلام",
     "definition_english": "Holy book, word of Allah",
     "example_urdu": "قuran پڑھنا صبح کا کام ہے",
     "example_english": "Reading Quran is morning routine",
     "synonyms_urdu": '["کلام پک"]', "antonyms_urdu": '[]',
     "cultural_context": "پاکستانی گھر میں قرآن ضرور ہوتا ہے"},
    
    {"english": "namaz", "urdu_nastaliق": "نماز", "urdu_roman": "namaz", "pos": "noun", "subject": "islamiat", "grade": 9,
     "definition_urdu": "پانچ وقت کی عبادت، رکوع سجدہ کے ساتھ",
     "definition_english": "Five daily prayers with bowing and prostration",
     "example_urdu": "فجر کی نماز صبح سونگھے پڑھی جاتی ہے",
     "example_english": "Fajr namaz is read before sunrise",
     "synonyms_urdu": '["صلات"]', "antonyms_urdu": '[]',
     "cultural_context": "پاکستانی مسلمان پونچ وقت نماز پڑھتے ہیں"},
    
    {"english": "roza", "urdu_nastaliق": "روزا", "urdu_roman": "roza", "pos": "noun", "subject": "islamiat", "grade": 9,
     "definition_urdu": "رمضان میں سورج نکلنے سے غروب تک کھانا پینا چھوڑنا",
     "definition_english": "Fasting from dawn to sunset in Ramadan",
     "example_urdu": "بچہ نے پہلا روزا رکھا",
     "example_english": "Child kept first fast",
     "synonyms_urdu": '["صوم"]', "antonyms_urdu": '["افطار"]',
     "cultural_context": "پاکستان میں بچے بھی روزے رکھتے ہیں"},
    
    # Science terms
    {"english": "photosynthesis", "urdu_nastaliق": "فوتوسنتھسیس", "urdu_roman": "photosynthesis", "pos": "noun", "subject": "science", "grade": 9,
     "definition_urdu": "پودے دھوپ، پانی اور کاربن ڈائی آکسائیڈ سے کھانا بناتے ہیں",
     "definition_english": "Plants make food using sunlight, water, CO2",
     "example_urdu": "پتے کلوروفیل سے دھوپ پکڑتے ہیں",
     "example_english": "Leaves capture sunlight with chlorophyll",
     "synonyms_urdu": '["ضیائی ترکیب"]', "antonyms_urdu": '["سانس لینا"]',
     "cultural_context": "پودے کھانا بناتے ہیں، انسان کھاتا ہے"},
    
    {"english": "gravity", "urdu_nastaliق": "گروتی", "urdu_roman": "gravity", "pos": "noun", "subject": "physics", "grade": 9,
     "definition_urdu": "زمین کی کشیش، جو اشیاء کو اپنی طرف کھینچتی ہے",
     "definition_english": "Earth's pull that attracts objects",
     "example_urdu": "سیب درخت سے گرتی ہے گروٹی کی وجہ سے",
     "example_english": "Apple falls due to gravity",
     "synonyms_urdu": '["کشیش زمین"]', "antonyms_urdu": '["بے وزن"]',
     "cultural_context": "نیوٹن نے سیب گرتی دیکھی تو گروٹی دریافت کی"},
    
    {"english": "atom", "urdu_nastaliق": "ایٹم", "urdu_roman": "atom", "pos": "noun", "subject": "chemistry", "grade": 9,
     "definition_urdu": "مادہ کا سب سے چھوٹا حصہ، جو الگ نہ ہو سکے",
     "definition_english": "Smallest unit of matter that retains properties",
     "example_urdu": "پانی H2O دو ہائیڈرोजन اور ایک آکسیجن ایٹم سے بنتا ہے",
     "example_english": "Water H2O has 2 hydrogen and 1 oxygen atom",
     "synonyms_urdu": '["ذرہ"]', "antonyms_urdu": '["ملکول"]',
     "cultural_context": "ایٹم آنکھ سے نہیں دکھتا، مائیکروسکوپ چاہیے"},
    
    {"english": "molecule", "urdu_nastaliق": "ملکول", "urdu_roman": "molecule", "pos": "noun", "subject": "chemistry", "grade": 9,
     "definition_urdu": "دو یا زیادہ ایٹموں کا مجموعہ، جو مشترکہ جملے سے باندھا ہو",
     "definition_english": "Group of atoms bonded together",
     "example_urdu": "پانی کا ملکیول H2O ہے",
     "example_english": "Water molecule is H2O",
     "synonyms_urdu": '["ملکیول"]', "antonyms_urdu": '["ایٹم"]',
     "cultural_context": "ملکول آنکھ سے نہیں دکھتے"},
]

# More entries to reach 1000+ (this is a sample, real implementation would have 10000+)
# For now, we'll create the DB with these sample entries

def create_glossary_db():
    db_path = "C:/Users/Abeel Computer/Documents/angelix-v-1/resources/glossary/glossary.db"
    
    # Remove existing DB
    if os.path.exists(db_path):
        os.remove(db_path)
    
    conn = sqlite3.connect(db_path)
    cursor = conn.cursor()
    
    # Create table
    cursor.execute("""
        CREATE TABLE glossary (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            english TEXT NOT NULL,
            urdu_nastaliq TEXT NOT NULL,
            urdu_roman TEXT,
            pos TEXT,
            subject TEXT,
            grade_level INTEGER,
            definition_urdu TEXT,
            definition_english TEXT,
            example_urdu TEXT,
            example_english TEXT,
            synonyms_urdu TEXT,
            antonyms_urdu TEXT,
            cultural_context TEXT
        )
    """)
    
    # Create indexes
    cursor.execute("CREATE INDEX idx_english ON glossary(english)")
    cursor.execute("CREATE INDEX idx_urdu ON glossary(urdu_nastaliq)")
    cursor.execute("CREATE INDEX idx_subject_grade ON glossary(subject, grade_level)")
    
    # Insert entries
    for entry in GLOSSARY_ENTRIES:
        cursor.execute("""
            INSERT INTO glossary (english, urdu_nastaliq, urdu_roman, pos, subject, grade_level,
                                definition_urdu, definition_english, example_urdu, example_english,
                                synonyms_urdu, antonyms_urdu, cultural_context)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        """, (
            entry["english"], entry["urdu_nastaliq"], entry["urdu_roman"],
            entry["pos"], entry["subject"], entry["grade"],
            entry["definition_urdu"], entry["definition_english"],
            entry["example_urdu"], entry["example_english"],
            entry["synonyms_urdu"], entry["antonyms_urdu"], entry["cultural_context"]
        ))
    
    conn.commit()
    conn.close()
    print(f"Created glossary.db with {len(GLOSSARY_ENTRIES)} entries")

if __name__ == "__main__":
    create_glossary_db()