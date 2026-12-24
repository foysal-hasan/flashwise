/// Demo decks: name, subject, colour, description, cards. A card line is
/// `question = answer` or a sentence with one `{{blank}}`.
const deckContent = <(String, String, int, String, String)>[
  (
    'World capitals',
    'Geography',
    0xFF6366F1,
    'The ones people get wrong most often.',
    '''
Capital of Australia = Canberra
Capital of Canada = Ottawa
Capital of Brazil = Brasília
Capital of Morocco = Rabat
Capital of Vietnam = Hanoi
Capital of Kenya = Nairobi
Capital of New Zealand = Wellington
Capital of Turkey = Ankara
Capital of Switzerland = Bern
Capital of Nigeria = Abuja
Capital of Kazakhstan = Astana
Capital of Myanmar = Naypyidaw''',
  ),
  (
    'Human anatomy',
    'Medicine',
    0xFFC9378F,
    'Module 1: bones, organs and muscles.',
    '''
Longest bone in the body = Femur
Medical name of the kneecap = Patella
Medical name of the collarbone = Clavicle
Largest organ of the body = Skin
Number of bones in an adult = 206
The {{diaphragm}} is the main muscle of breathing.
Insulin is made in the {{pancreas}}.
Bile is stored in the {{gallbladder}}.
Chamber that pumps blood to the body = Left ventricle
Smallest bone in the body = Stapes
Vessels that carry blood away from the heart = Arteries
Functional unit of the kidney = Nephron
Medical name of the shoulder blade = Scapula
The {{cerebellum}} coordinates movement and balance.''',
  ),
  (
    'Chemistry symbols',
    'Science',
    0xFF12A594,
    'Symbols that do not match the English name.',
    '''
Gold = Au
Silver = Ag
Iron = Fe
Sodium = Na
Potassium = K
Lead = Pb
Tin = Sn
Copper = Cu
Mercury = Hg
Tungsten = W
Antimony = Sb''',
  ),
  (
    'Flutter essentials',
    'Technology',
    0xFF0284C7,
    'Core ideas for the certification.',
    '''
Immutable description of part of a UI = Widget
Object that holds mutable data for a StatefulWidget = State
Method that schedules a rebuild after a change = setState
A {{Key}} preserves state when widgets move in the tree.
Constraints go down, sizes go up, and the {{parent}} sets position.
Constructor that builds list items lazily = ListView.builder
Method called once when a State object is created = initState
Where to release controllers = dispose
Widget that fills remaining space in a Row or Column = Expanded''',
  ),
  (
    'Cell biology',
    'Science',
    0xFF65A30D,
    'Organelles and what they do.',
    '''
{{Mitochondria}} produce most of the cell's ATP.
Proteins are assembled by {{ribosomes}}.
The {{Golgi apparatus}} modifies and packages proteins.
DNA is stored in the {{nucleus}}.
Plants capture light in {{chloroplasts}}.
Movement of water across a membrane = Osmosis
Division of a body cell into two identical cells = Mitosis
{{Lysosomes}} break down worn-out cell parts.
Division that produces sex cells = Meiosis''',
  ),
  (
    'Music theory',
    'Arts',
    0xFFD97706,
    'Terms from the grade 3 syllabus.',
    '''
Lines on a staff = 5
Italian for loud = Forte
Italian for soft = Piano
Gradually getting slower = Ritardando
Gradually getting louder = Crescendo
Sharps in G major = 1
Relative minor of C major = A minor
Beats in a semibreve in 4/4 = 4
Short and detached = Staccato''',
  ),
  (
    'Space facts',
    'Science',
    0xFF4338CA,
    'The solar system and beyond.',
    '''
Largest planet in the solar system = Jupiter
Hottest planet in the solar system = Venus
Closest star to Earth = The Sun
Moons of Mars = Phobos and Deimos
Galaxy that contains the solar system = Milky Way
First person in space = Yuri Gagarin
Largest moon of Saturn = Titan
Dwarf planet visited by New Horizons in 2015 = Pluto''',
  ),
  (
    'Psychology 101',
    'Science',
    0xFF8E4EC6,
    'Researchers and classic effects.',
    '''
Classical conditioning = Ivan Pavlov
Hierarchy of needs = Abraham Maslow
Operant conditioning = B. F. Skinner
Better recall of the first items in a list = Primacy effect
Better recall of the last items in a list = Recency effect
Discomfort from conflicting beliefs = Cognitive dissonance
Looking for evidence that agrees with you = Confirmation bias''',
  ),
  (
    'Art movements',
    'Arts',
    0xFFEA580C,
    'Match the painting with its movement.',
    '''
Water Lilies by Claude Monet = Impressionism
Guernica by Pablo Picasso = Cubism
The Persistence of Memory by Salvador Dalí = Surrealism
The Starry Night by Vincent van Gogh = Post-Impressionism
The Scream by Edvard Munch = Expressionism
Campbell's Soup Cans by Andy Warhol = Pop Art''',
  ),
];

/// Library decks: name, subject, author, colour, description, cards.
const libraryContent = <(String, String, String, int, String, String)>[
  (
    'Latin roots',
    'Languages',
    'Elena Marsh',
    0xFF0F766E,
    'Roots that unlock hundreds of English words.',
    '''
aqua = Water
terra = Earth
lux = Light
vita = Life
manus = Hand
scribere = To write
audire = To hear
videre = To see
tempus = Time
omnis = All''',
  ),
  (
    'Countries by continent',
    'Geography',
    'Jonah Pike',
    0xFF6366F1,
    'Quick placement practice for map quizzes.',
    '''
Suriname = South America
Laos = Asia
Moldova = Europe
Lesotho = Africa
Belize = North America
Samoa = Oceania
Bhutan = Asia
Gabon = Africa''',
  ),
  (
    'Circle and triangle formulas',
    'Science',
    'Priya Lowell',
    0xFF12A594,
    'The geometry you need without a formula sheet.',
    '''
Area of a circle = pi × r²
Circumference of a circle = 2 × pi × r
Area of a triangle = ½ × base × height
Sum of angles in a triangle = 180 degrees
Longest side of a right triangle = Hypotenuse
Line from the centre to the edge of a circle = Radius
Triangle with three equal sides = Equilateral''',
  ),
  (
    'Computing acronyms',
    'Technology',
    'Sam Whitford',
    0xFF0284C7,
    'What the letters stand for.',
    '''
CPU = Central processing unit
RAM = Random access memory
HTTP = Hypertext Transfer Protocol
URL = Uniform Resource Locator
SQL = Structured Query Language
API = Application programming interface
GPU = Graphics processing unit
DNS = Domain Name System''',
  ),
  (
    'Instruments of the orchestra',
    'Arts',
    'Mei Tanner',
    0xFFD97706,
    'Which family does it belong to?',
    '''
Violin = Strings
Oboe = Woodwind
Trombone = Brass
Timpani = Percussion
Cello = Strings
Flute = Woodwind
French horn = Brass''',
  ),
  (
    'First aid basics',
    'Medicine',
    'Omar Beckett',
    0xFFE5484D,
    'Vocabulary for a first aid course. Not a substitute for training.',
    '''
CPR stands for = Cardiopulmonary resuscitation
AED stands for = Automated external defibrillator
Severe allergic reaction = Anaphylaxis
Dangerously low body temperature = Hypothermia
Medical word for a broken bone = Fracture
Medical word for fainting = Syncope''',
  ),
];
