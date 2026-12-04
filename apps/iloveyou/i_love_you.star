"""
Applet: I Love You
Summary: I Love You in 50 languages
Description: Shows "I love you" in 50 languages, one at a time, with a phonetic guide to saying each one. Languages that aren't written in the Latin alphabet are shown in their common romanized form.
Author: Niki Blaker
"""

load("cache.star", "cache")
load("render.star", "canvas", "render")
load("schema.star", "schema")
load("time.star", "time")

WIDTH, HEIGHT = canvas.size()
SCALE = 2 if canvas.is2x() else 1

def is_square():
    w, h = canvas.size()
    return h == w

# Each entry is (language, phrase, pronunciation). Stressed syllables are in
# capitals. Languages written in other scripts use their usual romanization,
# because the display fonts only cover the Latin alphabet. Where the phrase
# changes with who is speaking or being spoken to, a common form is used and
# noted in the comment.
PHRASES = [
    ("English", "I love you", "eye LUV yoo"),
    ("Spanish", "Te amo", "teh AH-moh"),
    ("French", "Je t'aime", "zhuh TEM"),
    ("Italian", "Ti amo", "tee AH-moh"),
    ("German", "Ich liebe dich", "ikh LEE-buh dikh"),
    ("Portuguese", "Eu te amo", "EH-oo chee AH-moo"),
    ("Dutch", "Ik hou van jou", "ik HOW fahn YOW"),
    ("Swedish", "Jag älskar dig", "yah EL-skar day"),
    ("Norwegian", "Jeg elsker deg", "yai EL-sker dai"),
    ("Danish", "Jeg elsker dig", "yai EL-sker dai"),
    ("Finnish", "Minä rakastan sinua", "MIN-ah RAH-kahs-tahn SIN-oo-ah"),
    ("Icelandic", "Ég elska þig", "yehg EL-ska thikh"),
    ("Polish", "Kocham cię", "KOH-hahm chyeh"),
    ("Czech", "Miluji tě", "MIL-oo-yee tyeh"),
    ("Hungarian", "Szeretlek", "SEH-ret-lek"),
    ("Romanian", "Te iubesc", "teh yoo-BESK"),
    ("Croatian", "Volim te", "VOH-leem teh"),
    ("Lithuanian", "Aš tave myliu", "ahsh tah-VEH MEE-lyoo"),
    ("Russian", "Ya tebya lyublyu", "yah tee-BYAH lyoo-BLYOO"),
    ("Ukrainian", "Ya tebe kokhayu", "yah TEH-beh koh-KHAH-yoo"),
    ("Greek", "S'agapo", "sah-gah-POH"),
    ("Turkish", "Seni seviyorum", "SEH-nee seh-VEE-yoh-room"),
    # Arabic: said to a man; to a woman it's "Ana uhibbuki".
    ("Arabic", "Ana uhibbuka", "AH-nah oo-HIB-boo-kah"),
    # Hebrew: a man to a woman.
    ("Hebrew", "Ani ohev otach", "ah-NEE oh-HEV oh-TAKH"),
    ("Persian", "Dooset daram", "doo-SET dah-RAHM"),
    # Hindi, Urdu and Punjabi: a man speaking ("karti"/"kardi" for a woman).
    ("Hindi", "Main tumse pyar karta hoon", "main TUM-say pyaar KAR-taa hoon"),
    ("Urdu", "Main tum se mohabbat karta hoon", "main tum say moh-HAB-bat KAR-taa hoon"),
    ("Punjabi", "Main tainu pyar karda haan", "main TAI-noo pyaar KAR-daa haan"),
    ("Bengali", "Ami tomake bhalobashi", "AH-mee TOH-mah-keh BHAH-loh-bah-shee"),
    ("Tamil", "Naan unnai kaadhalikkiren", "naan UN-nai KAA-dhah-lik-kee-ren"),
    ("Telugu", "Nenu ninnu premistunnanu", "NAY-noo NIN-noo PRAY-mis-toon-nah-noo"),
    ("Mandarin", "Wo ai ni", "woh eye nee"),
    ("Cantonese", "Ngo oi nei", "ngaw oy nay"),
    ("Japanese", "Aishiteru", "eye-shee-teh-roo"),
    ("Korean", "Saranghae", "sah-rahng-heh"),
    # Vietnamese: a man to a woman ("Em yeu anh" the other way round).
    ("Vietnamese", "Anh yêu em", "ahn ee-OH em"),
    ("Thai", "Chan rak khun", "chahn RAHK koon"),
    ("Indonesian", "Aku cinta kamu", "AH-koo CHIN-tah KAH-moo"),
    ("Malay", "Saya cintakan awak", "SAH-yah chin-TAH-kahn AH-wahk"),
    ("Tagalog", "Mahal kita", "mah-HAHL kee-TAH"),
    ("Hawaiian", "Aloha au ia 'oe", "ah-LOH-hah OW EE-ah OH-eh"),
    ("Swahili", "Nakupenda", "nah-koo-PEN-dah"),
    ("Zulu", "Ngiyakuthanda", "ngee-yah-koo-TAHN-dah"),
    ("Afrikaans", "Ek is lief vir jou", "ek iss LEEF fer YOH"),
    ("Amharic", "Ewedishalehu", "eh-weh-DIH-shah-leh-hoo"),
    # Yoruba: tone marks and dotted vowels are dropped (Mo nífẹ̀ẹ́ rẹ);
    # the display fonts can't draw them.
    ("Yoruba", "Mo nife re", "moh nee-FEH reh"),
    ("Irish", "Tá grá agam duit", "taw GRAW AH-gum ditch"),
    ("Welsh", "Rwy'n dy garu di", "roon duh GAH-ree dee"),
    ("Scottish Gaelic", "Tha gaol agam ort", "hah GOOL AH-kum orsht"),
    ("Esperanto", "Mi amas vin", "mee AH-mahs veen"),
]

CACHE_KEY = "i_love_you_index"
CACHE_TTL = 60 * 60 * 24 * 90

# Scrolling: one step every DELAY ms. 2x panels move 2 pixels a step rather
# than halving the delay, so the text crosses the panel at the same speed
# without asking the display for twice as many frames.
DELAY = 80
STEP = SCALE
HOLD_START = 15
HOLD_END = 20

HEART_COLOR = "#ff2d55"
LANGUAGE_COLOR = "#ff8fab"
PHRASE_COLOR = "#ffffff"
PRONUNCIATION_COLOR = "#ffd166"

HEART = [
    ".XX.XX.",
    "XXXXXXX",
    "XXXXXXX",
    ".XXXXX.",
    "..XXX..",
    "...X...",
]

def fonts():
    if canvas.is2x():
        return "terminus-12", "terminus-16", "terminus-12"
    return "tom-thumb", "tb-8", "tom-thumb"

LANGUAGE_FONT, PHRASE_FONT, PRONUNCIATION_FONT = fonts()

def gcd(a, b):
    for _ in range(64):
        if b == 0:
            break
        a, b = b, a % b
    return a

def stride_for(n):
    # A step that is coprime with n visits every index once per n passes,
    # while jumping around so neighbouring entries don't show back to back.
    s = (n * 2) // 5 + 1
    for _ in range(n):
        if gcd(s, n) == 1:
            return s
        s += 1
    return 1

def next_index(n, shuffle):
    # Keep a counter so every language is shown once before any repeats. If
    # the cache is empty (first run, server restart), start from a
    # time-based position instead of always going back to the first one.
    stored = cache.get(CACHE_KEY)
    if stored != None and stored.isdigit():
        k = int(stored)
    else:
        k = time.now().unix // 600
    cache.set(CACHE_KEY, str(k + 1), ttl_seconds = CACHE_TTL)
    if shuffle:
        return (k * stride_for(n)) % n
    return k % n

def heart(pixel):
    rows = []
    for line in HEART:
        cells = []
        for c in line.elems():
            cells.append(render.Box(width = pixel, height = pixel, color = HEART_COLOR if c == "X" else "#0000"))
        rows.append(render.Row(children = cells))
    return render.Column(children = rows)

def overflow(text, font, width):
    # How many pixels wider than the space a line of text is (0 if it fits).
    return max(0, render.Text(text, font = font).size()[0] - width)

def forward(distance):
    # Offsets for gliding from the start to the end of a line.
    return list(range(STEP, distance, STEP))

def scroller(child, width, height, distance, vertical, longest):
    # Shows the start of the child for a moment, glides it along until its
    # far end lines up with the edge of the box, then holds there. Unlike
    # Marquee it never runs the text off screen and wraps it back in.
    #
    # Lines in a layout start together and move at the same speed, so they
    # scroll side by side; a line with less to show stops once its end is in
    # view while longer ones keep going. Every line must last the same number
    # of frames, though: pixlet loops a shorter animation back to its first
    # frame while longer ones are still playing, which makes the text jump. So
    # a line that finishes early holds until the one with the farthest to
    # travel (longest pixels) is done.
    ahead = forward(distance)
    frames = [0] * HOLD_START
    frames += ahead
    frames += [distance] * (HOLD_END + len(forward(longest)) - len(ahead))
    return render.Animation(children = [
        render.Box(
            width = width,
            height = height,
            child = render.Column(
                expanded = True,
                cross_align = "center",
                children = [render.Padding(pad = (0, -offset, 0, 0), child = child)],
            ) if vertical else render.Row(
                expanded = True,
                children = [render.Padding(pad = (-offset, 0, 0, 0), child = child)],
            ),
        )
        for offset in frames
    ])

def line(text, font, color, width, longest, centered = False):
    # A single line of text, left-aligned (or centered) when it fits and
    # scrolling when it doesn't.
    child = render.Text(text, font = font, color = color)
    text_width, text_height = child.size()
    if text_width <= width:
        if not centered:
            child = render.Row(expanded = True, children = [child])
        return render.Box(width = width, height = text_height, child = child)
    return scroller(child, width, text_height, text_width - width, False, longest)

def wrapped(text, font, color):
    # Word-wraps by measuring each candidate line, so the total height is
    # known up front (WrappedText can't report its size). Returns the widget
    # and its height.
    max_width = WIDTH - 2 * SCALE
    lines = []
    current = ""
    for word in text.split(" "):
        candidate = word if current == "" else current + " " + word
        if current == "" or render.Text(candidate, font = font).size()[0] <= max_width:
            current = candidate
        else:
            lines.append(current)
            current = word
    lines.append(current)
    texts = [render.Text(l, font = font, color = color) for l in lines]
    height = 0
    for t in texts:
        height += t.size()[1]
    return render.Column(cross_align = "center", children = texts), height

HEART_WIDTH = 7 * SCALE
HEART_GAP = 2 * SCALE
LANGUAGE_WIDTH = WIDTH - HEART_WIDTH - HEART_GAP - 2 * SCALE

# Left edge shared by the heart and the text lines on wide panels.
MARGIN = SCALE

def header(language, longest):
    # Heart on the left, language name beside it.
    return render.Padding(
        pad = (MARGIN, 0, SCALE, 0),
        child = render.Row(
            cross_align = "center",
            children = [
                heart(SCALE),
                render.Box(width = HEART_GAP, height = 1),
                line(language, LANGUAGE_FONT, LANGUAGE_COLOR, LANGUAGE_WIDTH, longest),
            ],
        ),
    )

def wide_layout(language, phrase, pronunciation, show_pronunciation):
    longest = max(
        overflow(language, LANGUAGE_FONT, LANGUAGE_WIDTH),
        overflow(phrase, PHRASE_FONT, WIDTH - MARGIN),
        overflow(pronunciation, PRONUNCIATION_FONT, WIDTH - MARGIN) if show_pronunciation else 0,
    )
    children = [
        header(language, longest),
        render.Padding(
            pad = (MARGIN, 0, 0, 0),
            child = line(phrase, PHRASE_FONT, PHRASE_COLOR, WIDTH - MARGIN, longest),
        ),
    ]
    if show_pronunciation:
        children.append(render.Padding(
            pad = (MARGIN, 0, 0, 0),
            child = line(pronunciation, PRONUNCIATION_FONT, PRONUNCIATION_COLOR, WIDTH - MARGIN, longest),
        ))
    return render.Column(
        expanded = True,
        main_align = "space_evenly",
        cross_align = "start",
        children = children,
    )

def square_layout(language, phrase, pronunciation, show_pronunciation):
    # A square panel has room to wrap the phrase and pronunciation instead of
    # scrolling them sideways. If a long one still doesn't fit, it scrolls up.
    phrase_text, content_height = wrapped(phrase, PHRASE_FONT, PHRASE_COLOR)
    body = [phrase_text]
    if show_pronunciation:
        pronunciation_text, pronunciation_height = wrapped(pronunciation, PRONUNCIATION_FONT, PRONUNCIATION_COLOR)
        body.append(render.Box(height = 3, width = 1))
        body.append(pronunciation_text)
        content_height += 3 + pronunciation_height
    body_height = HEIGHT - 23
    content = render.Column(cross_align = "center", children = body)
    body_distance = max(0, content_height - body_height)
    longest = max(overflow(language, LANGUAGE_FONT, WIDTH), body_distance)

    if body_distance == 0:
        scrolled = render.Box(width = WIDTH, height = body_height, child = content)
    else:
        scrolled = scroller(content, WIDTH, body_height, body_distance, True, longest)
    top = render.Column(
        cross_align = "center",
        children = [
            render.Box(height = 2, width = 1),
            heart(2),
            render.Box(height = 2, width = 1),
            line(language, LANGUAGE_FONT, LANGUAGE_COLOR, WIDTH, longest, centered = True),
        ],
    )
    return render.Column(
        cross_align = "center",
        children = [
            top,
            render.Box(height = 3, width = 1),
            scrolled,
        ],
    )

def main(config):
    shuffle = config.get("order", "shuffle") != "list"
    show_pronunciation = config.bool("pronunciation", True)

    language, phrase, pronunciation = PHRASES[next_index(len(PHRASES), shuffle)]

    if is_square():
        child = square_layout(language, phrase, pronunciation, show_pronunciation)
    else:
        child = wide_layout(language, phrase, pronunciation, show_pronunciation)

    return render.Root(
        delay = DELAY,
        show_full_animation = True,
        child = child,
    )

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Dropdown(
                id = "order",
                name = "Order",
                desc = "Show the languages mixed up or in list order.",
                icon = "shuffle",
                default = "shuffle",
                options = [
                    schema.Option(display = "Mixed up", value = "shuffle"),
                    schema.Option(display = "In order", value = "list"),
                ],
            ),
            schema.Toggle(
                id = "pronunciation",
                name = "Pronunciation",
                desc = "Show how to say each phrase.",
                icon = "comment",
                default = True,
            ),
        ],
    )
