"""
Applet: Two Day Trivia
Summary: Trivia from May 21 & Sep 7
Description: Scrolls history from May 21 and September 7: famous events, birthdays and other moments from any year. It alternates between the two dates and works through every fact, in a shuffled order, before repeating.
Author: Niki Blaker
"""

load("cache.star", "cache")
load("encoding/base64.star", "base64")
load("random.star", "random")
load("render.star", "canvas", "render")
load("schema.star", "schema")

# Type icons, 8x8 for standard panels and 16x16 for 2x. Embedded so the
# app works as a single uploaded file.
BOOK_ICON = base64.decode("iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAYAAADED76LAAAALElEQVR42mNgIAbcfHbiPwhj5YMY/YuqwBgmgcxnwKkTyqeSCbgciSyGEwAAT3Vw7bWQ0bIAAAAASUVORK5CYII=")
BOOK_ICON_2X = base64.decode("iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAANUlEQVR42mNgGDTg5rMT/5ExqfLkGwAT6F9UhYLRNeCSp54B5HqJegaMhgEmJmQg9QwYcAAAbznDwLtJ87EAAAAASUVORK5CYII=")
BORN_ICON = base64.decode("iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAYAAADED76LAAAAMklEQVR42mNgQAIfulb8B2EGXODbtR3/QRinBDpGUQAzHobhCnDphpuCTTeKKQRNIAQApAyH4UmzkBcAAAAASUVORK5CYII=")
BORN_ICON_2X = base64.decode("iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAQUlEQVR42mNgwAE+dK34j4wZSAUUG/Dt2o7/yJj2BqBrIIRpZwB64KFj6htAqtMxvEI1Awg5HadXqGbAwIXBgAMAnDYfn77BiQ4AAAAASUVORK5CYII=")
DIED_ICON = base64.decode("iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAYAAADED76LAAAAJUlEQVR42mNggIKbp3f8R8YMyABdEkMRUQr6W8tRMD1NwCUJwwAElJqJSBArLwAAAABJRU5ErkJggg==")
DIED_ICON_2X = base64.decode("iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAMklEQVR42mNgQAM3T+/4jw8zEAJkG0BII0GDhpEB/a3leDHtDRgNg4EIA1I1YhhEqQEA3eJqP0KYn1EAAAAASUVORK5CYII=")
EVENT_ICON = base64.decode("iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAYAAADED76LAAAAK0lEQVR42mNgAIIHVVn/GdAAXOzz48P/8WHiFDDgACgKsNGkm4DVNEKOBACxr44XSNfn6wAAAABJRU5ErkJggg==")
EVENT_ICON_2X = base64.decode("iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAN0lEQVR42mNggIIHVVn/QZiBAMCpjmwDPj8+/J8SPJwMYCAR0M4AYvm0M2DwhAHRXqOaAQOWEgGgqjh3xd2CPQAAAABJRU5ErkJggg==")
MOVIE_ICON = base64.decode("iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAYAAADED76LAAAAKElEQVR42mP4eGXW/+woq/+4aAZ8kiCagSAAqcKHGWDGYcNwBbQ1AQC9HKERXp2vVwAAAABJRU5ErkJggg==")
MOVIE_ICON_2X = base64.decode("iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAANUlEQVR42mP4eGXWfxDOjrICY1L5DBQbQK5GGJ9yAwYewJxCLqaeAbDAIRZT34DRMBjAMAAA28eEX+iVF4kAAAAASUVORK5CYII=")
SONG_ICON = base64.decode("iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAYAAADED76LAAAAI0lEQVR42mNggIIvxy//x4YZSFLAgAaopACbfShiBBUQsh8AQgtxoRHxZ0sAAAAASUVORK5CYII=")
SONG_ICON_2X = base64.decode("iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAKElEQVR42mNgQANfjl/+TwpmGMYGMBAAowZQ0wBiowenumFgwIBHHwAb08aQVtNH5gAAAABJRU5ErkJggg==")
TV_ICON = base64.decode("iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAYAAADED76LAAAALElEQVR42mNgAII759/9Z0AC6HwUQQxJkAA+DFZQm7UYK6aiArxuwOUtmBgAvDOSQ7RPhyAAAAAASUVORK5CYII=")
TV_ICON_2X = base64.decode("iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAO0lEQVR42mNggII759/9B2EGHICQPOUG4FJItEayDYApIBdTz4DarMUk4VEDaGHAwKUDUtM8TnXkGgAAARFJJ8MbhM8AAAAASUVORK5CYII=")

WIDTH, HEIGHT = canvas.size()
SCALE = 2 if canvas.is2x() else 1

def is_square():
    w, h = canvas.size()
    return h == w

# Each fact is (year, kind, name, description).
# Kinds: "event", "born", "died", "song", "movie", "book", "tv".
# The name is shown on its own line next to the kind's icon; the description
# scrolls underneath it.
# Songs are the Billboard Hot 100 No. 1 for the chart week containing the date;
# movies are the No. 1 film at the U.S. box office for that week; books are the
# New York Times No. 1 fiction best seller for the list in effect on the date;
# TV shows are the top-rated U.S. show of the season ending around May 21 (or
# just ended by Sep 7).
MAY_21 = [
    (996, "event", "Otto III Crowned", "Sixteen-year-old Otto III is crowned Holy Roman Emperor."),
    (1471, "born", "Albrecht Durer", "Master of Renaissance painting and engraving. Born in Nuremberg."),
    (1502, "event", "Saint Helena Found", "Portuguese navigator Joao da Nova discovers the remote Atlantic island of Saint Helena."),
    (1527, "born", "Philip II of Spain", "The king who sent the Spanish Armada against England."),
    (1542, "died", "Hernando de Soto", "The Spanish explorer dies on the banks of the Mississippi River."),
    (1674, "event", "Sobieski Elected King", "Polish nobles elect war hero John Sobieski as King of Poland."),
    (1688, "born", "Alexander Pope", "The poet who wrote \"to err is human, to forgive divine\"."),
    (1703, "event", "Defoe Jailed", "Daniel Defoe is jailed for seditious libel, years before he writes Robinson Crusoe."),
    (1780, "born", "Elizabeth Fry", "Prison reformer once pictured on England's 5 pound note."),
    (1792, "born", "Gaspard-Gustave de Coriolis", "Namesake of the Coriolis effect. Born in Paris."),
    (1799, "event", "Siege of Acre Ends", "Napoleon gives up his two-month siege of Acre, a turning point in his Egypt campaign."),
    (1799, "born", "Mary Anning", "Pioneering fossil hunter of England's Jurassic Coast."),
    (1809, "event", "Battle of Aspern-Essling", "The Battle of Aspern-Essling begins, soon handing Napoleon his first major defeat in a decade."),
    (1832, "event", "First Democratic Convention", "The first Democratic National Convention opens in Baltimore, Maryland."),
    (1844, "born", "Henri Rousseau", "Self-taught painter of dreamlike jungles. Born in France."),
    (1850, "born", "Giuseppe Mercalli", "His scale measures how strongly earthquakes are felt."),
    (1851, "event", "Colombia Ends Slavery", "Colombia abolishes slavery."),
    (1860, "born", "Willem Einthoven", "Inventor of the electrocardiogram (ECG)."),
    (1863, "event", "Seventh-day Adventists", "The Seventh-day Adventist Church is formally organized in Battle Creek, Michigan."),
    (1864, "event", "Ionian Islands Join Greece", "The Ionian Islands, including Corfu, are reunited with Greece."),
    (1871, "event", "Rigi Railway Opens", "Europe's first mountain rack railway opens on Mount Rigi in Switzerland."),
    (1873, "born", "Hans Berger", "Inventor of the EEG brainwave recording. Born in Germany."),
    (1881, "event", "American Red Cross", "Clara Barton founds the American Red Cross."),
    (1894, "event", "Manchester Ship Canal", "Queen Victoria officially opens the Manchester Ship Canal."),
    (1898, "born", "Armand Hammer", "Oil tycoon behind Occidental Petroleum. Born in New York City."),
    (1902, "born", "Marcel Breuer", "Bauhaus designer of the tubular steel Wassily chair."),
    (1904, "event", "FIFA Founded", "FIFA, the world governing body of soccer, is founded in Paris."),
    (1904, "born", "Fats Waller", "Jazz pianist and composer of \"Ain't Misbehavin'\". Born in New York City."),
    (1911, "event", "Treaty of Ciudad Juarez", "The Treaty of Ciudad Juarez ends the first phase of the Mexican Revolution."),
    (1916, "event", "British Summer Time", "Britain sets its clocks forward for the first time as British Summer Time begins."),
    (1916, "born", "Harold Robbins", "Best-selling author of The Carpetbaggers. Born in New York City."),
    (1917, "event", "War Graves Commission", "The Imperial War Graves Commission is founded to care for the graves of WWI soldiers."),
    (1917, "event", "Great Atlanta Fire", "The Great Atlanta Fire burns 300 acres and destroys nearly 2,000 homes."),
    (1917, "born", "Raymond Burr", "TV's Perry Mason and Ironside. Born in British Columbia."),
    (1921, "born", "Andrei Sakharov", "Soviet physicist and Nobel Peace Prize winner. Born in Moscow."),
    (1921, "born", "Sandy Douglas", "Made OXO, one of the first video games. Born in England."),
    (1925, "event", "Doktor Faust Premieres", "Busoni's opera Doktor Faust, left unfinished at his death, premieres in Dresden."),
    (1927, "event", "Lindbergh Lands in Paris", "Charles Lindbergh lands in Paris after the first solo nonstop flight across the Atlantic."),
    (1932, "event", "Amelia Earhart", "Amelia Earhart lands in a Northern Ireland pasture, the first woman to fly solo across the Atlantic."),
    (1934, "event", "Oskaloosa, Iowa", "Oskaloosa, Iowa, becomes the first U.S. town to fingerprint all of its citizens."),
    (1935, "died", "Jane Addams", "The first American woman to win the Nobel Peace Prize dies in Chicago."),
    (1937, "event", "North Pole-1", "The Soviet station North Pole-1 becomes the first research camp on drifting Arctic ice."),
    (1939, "event", "National War Memorial", "King George VI unveils the Canadian National War Memorial in Ottawa."),
    (1941, "born", "Ronald Isley", "Lead singer of The Isley Brothers. Born in Cincinnati."),
    (1945, "event", "Bogart Weds Bacall", "Humphrey Bogart marries Lauren Bacall, his co-star in To Have and Have Not."),
    (1948, "born", "Leo Sayer", "Singer of \"You Make Me Feel Like Dancing\". Born in England."),
    (1951, "event", "The Ninth Street Show", "The Ninth Street Show opens in New York, a coming-out party for abstract expressionism."),
    (1951, "born", "Al Franken", "Comedian, writer and U.S. Senator. Born in New York City."),
    (1952, "born", "Mr. T", "Star of The A-Team and Rocky III. Born in Chicago."),
    (1957, "born", "Judge Reinhold", "Actor in Fast Times at Ridgemont High and Beverly Hills Cop."),
    (1966, "born", "Lisa Edelstein", "Dr. Cuddy on the TV series House. Born in New Jersey."),
    (1972, "event", "Pieta Attacked", "Michelangelo's Pieta is damaged by a hammer-wielding vandal in St. Peter's Basilica."),
    (1972, "born", "The Notorious B.I.G.", "One of hip-hop's greatest rappers. Born in Brooklyn."),
    (1973, "born", "Noel Fielding", "Comedian of The Mighty Boosh and Great British Bake Off host."),
    (1974, "born", "Fairuza Balk", "Star of The Craft. Born in Point Reyes, California."),
    (1979, "event", "Elton John in the USSR", "Elton John becomes the first Western pop star to tour the Soviet Union, playing Leningrad."),
    (1980, "event", "The Empire Strikes Back", "The Empire Strikes Back opens in theaters, revealing one of cinema's most famous twists."),
    (1980, "born", "Gotye", "Singer of \"Somebody That I Used to Know\". Born in Belgium."),
    (1981, "event", "MGM Buys United Artists", "After the flop of Heaven's Gate, Transamerica sells United Artists to MGM."),
    (1992, "event", "Carson's Last Guests", "Robin Williams and Bette Midler are the final guests on Johnny Carson's Tonight Show."),
    (1994, "born", "Tom Daley", "British Olympic diving champion. Born in Plymouth, England."),
    (1998, "event", "Suharto Resigns", "Indonesian President Suharto resigns after 31 years in power."),
    (2000, "died", "Sir John Gielgud", "One of the great Shakespearean actors dies at 96."),
    (2005, "event", "Kingda Ka Opens", "Kingda Ka, then the world's tallest roller coaster, opens in New Jersey."),
    (2006, "event", "Montenegro Votes", "Montenegro votes for independence from its union with Serbia."),
    (2010, "event", "IKAROS Launches", "Japan launches IKAROS, the first spacecraft to sail between planets on sunlight."),
    (2011, "event", "The Rapture That Wasn't", "Radio preacher Harold Camping's predicted end of the world comes and goes."),
    (2017, "event", "Ringling Bros. Final Show", "Ringling Bros. and Barnum & Bailey Circus performs its final show after 146 years."),
    (1965, "song", "Ticket to Ride", "By The Beatles. No. 1 on the Billboard Hot 100."),
    (1966, "song", "Monday, Monday", "By The Mamas & the Papas. No. 1 on the Billboard Hot 100."),
    (1967, "song", "Groovin'", "By The Young Rascals. No. 1 on the Billboard Hot 100."),
    (1968, "song", "Tighten Up", "By Archie Bell & the Drells. No. 1 on the Billboard Hot 100."),
    (1969, "song", "Get Back", "By The Beatles with Billy Preston. No. 1 on the Billboard Hot 100."),
    (1970, "song", "American Woman / No Sugar Tonight", "By The Guess Who. No. 1 on the Billboard Hot 100."),
    (1971, "song", "Joy to the World", "By Three Dog Night. No. 1 on the Billboard Hot 100."),
    (1972, "song", "Oh Girl", "By The Chi-Lites. No. 1 on the Billboard Hot 100."),
    (1973, "song", "Frankenstein", "By The Edgar Winter Group. No. 1 on the Billboard Hot 100."),
    (1974, "song", "The Streak", "By Ray Stevens. No. 1 on the Billboard Hot 100."),
    (1975, "song", "Shining Star", "By Earth, Wind & Fire. No. 1 on the Billboard Hot 100."),
    (1976, "song", "Silly Love Songs", "By Wings. No. 1 on the Billboard Hot 100."),
    (1977, "song", "Sir Duke", "By Stevie Wonder. No. 1 on the Billboard Hot 100."),
    (1978, "song", "With a Little Luck", "By Wings. No. 1 on the Billboard Hot 100."),
    (1979, "song", "Reunited", "By Peaches & Herb. No. 1 on the Billboard Hot 100."),
    (1980, "song", "Call Me", "By Blondie. No. 1 on the Billboard Hot 100."),
    (1981, "song", "Bette Davis Eyes", "By Kim Carnes. No. 1 on the Billboard Hot 100."),
    (1982, "song", "Ebony and Ivory", "By Paul McCartney and Stevie Wonder. No. 1 on the Billboard Hot 100."),
    (1983, "song", "Let's Dance", "By David Bowie. No. 1 on the Billboard Hot 100."),
    (1984, "song", "Let's Hear It for the Boy", "By Deniece Williams. No. 1 on the Billboard Hot 100."),
    (1985, "song", "Everything She Wants", "By Wham!. No. 1 on the Billboard Hot 100."),
    (1986, "song", "Greatest Love of All", "By Whitney Houston. No. 1 on the Billboard Hot 100."),
    (1987, "song", "With or Without You", "By U2. No. 1 on the Billboard Hot 100."),
    (1988, "song", "Anything for You", "By Gloria Estefan and Miami Sound Machine. No. 1 on the Billboard Hot 100."),
    (1989, "song", "Forever Your Girl", "By Paula Abdul. No. 1 on the Billboard Hot 100."),
    (1990, "song", "Vogue", "By Madonna. No. 1 on the Billboard Hot 100."),
    (1991, "song", "I Don't Wanna Cry", "By Mariah Carey. No. 1 on the Billboard Hot 100."),
    (1992, "song", "Jump", "By Kris Kross. No. 1 on the Billboard Hot 100."),
    (1993, "song", "That's the Way Love Goes", "By Janet Jackson. No. 1 on the Billboard Hot 100."),
    (1994, "song", "I Swear", "By All-4-One. No. 1 on the Billboard Hot 100."),
    (1995, "song", "This Is How We Do It", "By Montell Jordan. No. 1 on the Billboard Hot 100."),
    (1996, "song", "Tha Crossroads", "By Bone Thugs-n-Harmony. No. 1 on the Billboard Hot 100."),
    (1997, "song", "MMMBop", "By Hanson. No. 1 on the Billboard Hot 100."),
    (1998, "song", "My All", "By Mariah Carey. No. 1 on the Billboard Hot 100."),
    (1999, "song", "Livin' la Vida Loca", "By Ricky Martin. No. 1 on the Billboard Hot 100."),
    (2000, "song", "Maria Maria", "By Santana featuring The Product G&B. No. 1 on the Billboard Hot 100."),
    (2001, "song", "All for You", "By Janet Jackson. No. 1 on the Billboard Hot 100."),
    (2002, "song", "Foolish", "By Ashanti. No. 1 on the Billboard Hot 100."),
    (2003, "song", "Get Busy", "By Sean Paul. No. 1 on the Billboard Hot 100."),
    (2004, "song", "Burn", "By Usher. No. 1 on the Billboard Hot 100."),
    (2005, "song", "Hollaback Girl", "By Gwen Stefani. No. 1 on the Billboard Hot 100."),
    (2006, "song", "SOS", "By Rihanna. No. 1 on the Billboard Hot 100."),
    (2007, "song", "Buy U a Drank (Shawty Snappin')", "By T-Pain featuring Yung Joc. No. 1 on the Billboard Hot 100."),
    (2008, "song", "Take a Bow", "By Rihanna. No. 1 on the Billboard Hot 100."),
    (2009, "song", "Boom Boom Pow", "By The Black Eyed Peas. No. 1 on the Billboard Hot 100."),
    (2010, "song", "Not Afraid", "By Eminem. No. 1 on the Billboard Hot 100."),
    (2011, "song", "Rolling in the Deep", "By Adele. No. 1 on the Billboard Hot 100."),
    (2012, "song", "Somebody That I Used to Know", "By Gotye featuring Kimbra. No. 1 on the Billboard Hot 100."),
    (2013, "song", "Can't Hold Us", "By Macklemore & Ryan Lewis featuring Ray Dalton. No. 1 on the Billboard Hot 100."),
    (2014, "song", "All of Me", "By John Legend. No. 1 on the Billboard Hot 100."),
    (2015, "song", "See You Again", "By Wiz Khalifa featuring Charlie Puth. No. 1 on the Billboard Hot 100."),
    (2016, "song", "One Dance", "By Drake featuring Wizkid and Kyla. No. 1 on the Billboard Hot 100."),
    (2017, "song", "Despacito", "By Luis Fonsi and Daddy Yankee featuring Justin Bieber. No. 1 on the Billboard Hot 100."),
    (2018, "song", "This Is America", "By Childish Gambino. No. 1 on the Billboard Hot 100."),
    (2019, "song", "Old Town Road", "By Lil Nas X featuring Billy Ray Cyrus. No. 1 on the Billboard Hot 100."),
    (2020, "song", "Stuck with U", "By Ariana Grande and Justin Bieber. No. 1 on the Billboard Hot 100."),
    (2021, "song", "Leave the Door Open", "By Silk Sonic. No. 1 on the Billboard Hot 100."),
    (2022, "song", "First Class", "By Jack Harlow. No. 1 on the Billboard Hot 100."),
    (2023, "song", "Last Night", "By Morgan Wallen. No. 1 on the Billboard Hot 100."),
    (2024, "song", "I Had Some Help", "By Post Malone featuring Morgan Wallen. No. 1 on the Billboard Hot 100."),
    (2025, "song", "Luther", "By Kendrick Lamar and SZA. No. 1 on the Billboard Hot 100."),
    (2026, "song", "Choosin' Texas", "By Ella Langley. No. 1 on the Billboard Hot 100."),
    (1965, "movie", "The Sound of Music", "The No. 1 movie at the U.S. box office."),
    (1966, "movie", "The Sound of Music", "The No. 1 movie at the U.S. box office."),
    (1967, "movie", "Casino Royale", "The No. 1 movie at the U.S. box office."),
    (1968, "movie", "The Graduate", "The No. 1 movie at the U.S. box office."),
    (1969, "movie", "Oliver!", "The No. 1 movie at the U.S. box office."),
    (1970, "movie", "Airport", "The No. 1 movie at the U.S. box office."),
    (1971, "movie", "Sweet Sweetback's Baadasssss Song", "The No. 1 movie at the U.S. box office."),
    (1972, "movie", "The Godfather", "The No. 1 movie at the U.S. box office."),
    (1973, "movie", "Last Tango in Paris", "The No. 1 movie at the U.S. box office."),
    (1974, "movie", "The Sting", "The No. 1 movie at the U.S. box office."),
    (1975, "movie", "The Happy Hooker", "The No. 1 movie at the U.S. box office."),
    (1976, "movie", "The Missouri Breaks", "The No. 1 movie at the U.S. box office."),
    (1977, "movie", "The Greatest", "The No. 1 movie at the U.S. box office."),
    (1978, "movie", "The Greek Tycoon", "The No. 1 movie at the U.S. box office."),
    (1979, "movie", "Manhattan", "The No. 1 movie at the U.S. box office."),
    (1980, "movie", "Friday the 13th", "The No. 1 movie at the U.S. box office."),
    (1981, "movie", "Bustin' Loose", "The No. 1 movie at the U.S. box office."),
    (1982, "movie", "Conan the Barbarian", "The No. 1 movie at the U.S. box office."),
    (1983, "movie", "Spacehunter: Adventures in the Forbidden Zone", "The No. 1 movie at the U.S. box office."),
    (1984, "movie", "Indiana Jones and the Temple of Doom", "The No. 1 movie at the U.S. box office."),
    (1985, "movie", "Rambo: First Blood Part II", "The No. 1 movie at the U.S. box office."),
    (1986, "movie", "Cobra", "The No. 1 movie at the U.S. box office."),
    (1987, "movie", "Beverly Hills Cop II", "The No. 1 movie at the U.S. box office."),
    (1988, "movie", "Willow", "The No. 1 movie at the U.S. box office."),
    (1989, "movie", "See No Evil, Hear No Evil", "The No. 1 movie at the U.S. box office."),
    (1990, "movie", "Back to the Future Part III", "The No. 1 movie at the U.S. box office."),
    (1991, "movie", "Backdraft", "The No. 1 movie at the U.S. box office."),
    (1992, "movie", "Lethal Weapon 3", "The No. 1 movie at the U.S. box office."),
    (1993, "movie", "Sliver", "The No. 1 movie at the U.S. box office."),
    (1994, "movie", "Maverick", "The No. 1 movie at the U.S. box office."),
    (1995, "movie", "Die Hard with a Vengeance", "The No. 1 movie at the U.S. box office."),
    (1996, "movie", "Mission: Impossible", "The No. 1 movie at the U.S. box office."),
    (1997, "movie", "The Lost World: Jurassic Park", "The No. 1 movie at the U.S. box office."),
    (1998, "movie", "Godzilla", "The No. 1 movie at the U.S. box office."),
    (1999, "movie", "Star Wars: Episode I - The Phantom Menace", "The No. 1 movie at the U.S. box office."),
    (2000, "movie", "Dinosaur", "The No. 1 movie at the U.S. box office."),
    (2001, "movie", "Pearl Harbor", "The No. 1 movie at the U.S. box office."),
    (2002, "movie", "Star Wars: Episode II - Attack of the Clones", "The No. 1 movie at the U.S. box office."),
    (2003, "movie", "Bruce Almighty", "The No. 1 movie at the U.S. box office."),
    (2004, "movie", "Shrek 2", "The No. 1 movie at the U.S. box office."),
    (2005, "movie", "Star Wars: Episode III - Revenge of the Sith", "The No. 1 movie at the U.S. box office."),
    (2006, "movie", "The Da Vinci Code", "The No. 1 movie at the U.S. box office."),
    (2007, "movie", "Pirates of the Caribbean: At World's End", "The No. 1 movie at the U.S. box office."),
    (2008, "movie", "Indiana Jones and the Kingdom of the Crystal Skull", "The No. 1 movie at the U.S. box office."),
    (2009, "movie", "Night at the Museum: Battle of the Smithsonian", "The No. 1 movie at the U.S. box office."),
    (2010, "movie", "Shrek Forever After", "The No. 1 movie at the U.S. box office."),
    (2011, "movie", "Pirates of the Caribbean: On Stranger Tides", "The No. 1 movie at the U.S. box office."),
    (2012, "movie", "Men in Black 3", "The No. 1 movie at the U.S. box office."),
    (2013, "movie", "Fast & Furious 6", "The No. 1 movie at the U.S. box office."),
    (2014, "movie", "X-Men: Days of Future Past", "The No. 1 movie at the U.S. box office."),
    (2015, "movie", "Tomorrowland", "The No. 1 movie at the U.S. box office."),
    (2016, "movie", "The Angry Birds Movie", "The No. 1 movie at the U.S. box office."),
    (2017, "movie", "Alien: Covenant", "The No. 1 movie at the U.S. box office."),
    (2018, "movie", "Solo: A Star Wars Story", "The No. 1 movie at the U.S. box office."),
    (2019, "movie", "Aladdin", "The No. 1 movie at the U.S. box office."),
    (2020, "movie", "Theaters Closed", "Most U.S. movie theaters are closed by the COVID-19 pandemic, so there is no official No. 1 movie."),
    (2021, "movie", "Spiral", "The No. 1 movie at the U.S. box office."),
    (2022, "movie", "Doctor Strange in the Multiverse of Madness", "The No. 1 movie at the U.S. box office."),
    (2023, "movie", "Fast X", "The No. 1 movie at the U.S. box office."),
    (2024, "movie", "Furiosa: A Mad Max Saga", "The No. 1 movie at the U.S. box office."),
    (2025, "movie", "Lilo & Stitch", "The No. 1 movie at the U.S. box office."),
    (2026, "movie", "Star Wars: The Mandalorian and Grogu", "The No. 1 movie at the U.S. box office."),
    (1965, "book", "Up the Down Staircase", "By Bel Kaufman. No. 1 on The New York Times fiction best-seller list."),
    (1966, "book", "Valley of the Dolls", "By Jacqueline Susann. No. 1 on The New York Times fiction best-seller list."),
    (1967, "book", "The Arrangement", "By Elia Kazan. No. 1 on The New York Times fiction best-seller list."),
    (1968, "book", "Airport", "By Arthur Hailey. No. 1 on The New York Times fiction best-seller list."),
    (1969, "book", "Portnoy's Complaint", "By Philip Roth. No. 1 on The New York Times fiction best-seller list."),
    (1970, "book", "Love Story", "By Erich Segal. No. 1 on The New York Times fiction best-seller list."),
    (1971, "book", "The Passions of the Mind", "By Irving Stone. No. 1 on The New York Times fiction best-seller list."),
    (1972, "book", "The Winds of War", "By Herman Wouk. No. 1 on The New York Times fiction best-seller list."),
    (1973, "book", "Once Is Not Enough", "By Jacqueline Susann. No. 1 on The New York Times fiction best-seller list."),
    (1974, "book", "Watership Down", "By Richard Adams. No. 1 on The New York Times fiction best-seller list."),
    (1975, "book", "The Moneychangers", "By Arthur Hailey. No. 1 on The New York Times fiction best-seller list."),
    (1976, "book", "1876", "By Gore Vidal. No. 1 on The New York Times fiction best-seller list."),
    (1977, "book", "Oliver's Story", "By Erich Segal. No. 1 on The New York Times fiction best-seller list."),
    (1978, "book", "Bloodline", "By Sidney Sheldon. No. 1 on The New York Times fiction best-seller list."),
    (1979, "book", "The Matarese Circle", "By Robert Ludlum. No. 1 on The New York Times fiction best-seller list."),
    (1980, "book", "The Bourne Identity", "By Robert Ludlum. No. 1 on The New York Times fiction best-seller list."),
    (1981, "book", "Noble House", "By James Clavell. No. 1 on The New York Times fiction best-seller list."),
    (1982, "book", "The Parsifal Mosaic", "By Robert Ludlum. No. 1 on The New York Times fiction best-seller list."),
    (1983, "book", "The Little Drummer Girl", "By John le Carre. No. 1 on The New York Times fiction best-seller list."),
    (1984, "book", "The Aquitaine Progression", "By Robert Ludlum. No. 1 on The New York Times fiction best-seller list."),
    (1985, "book", "Thinner", "By Richard Bachman (Stephen King). No. 1 on The New York Times fiction best-seller list."),
    (1986, "book", "A Perfect Spy", "By John le Carre. No. 1 on The New York Times fiction best-seller list."),
    (1987, "book", "Fine Things", "By Danielle Steel. No. 1 on The New York Times fiction best-seller list."),
    (1988, "book", "Zoya", "By Danielle Steel. No. 1 on The New York Times fiction best-seller list."),
    (1989, "book", "The Satanic Verses", "By Salman Rushdie. No. 1 on The New York Times fiction best-seller list."),
    (1990, "book", "The Stand", "By Stephen King. No. 1 on The New York Times fiction best-seller list."),
    (1991, "book", "Loves Music, Loves to Dance", "By Mary Higgins Clark. No. 1 on The New York Times fiction best-seller list."),
    (1992, "book", "Jewels", "By Danielle Steel. No. 1 on The New York Times fiction best-seller list."),
    (1993, "book", "The Bridges of Madison County", "By Robert James Waller. No. 1 on The New York Times fiction best-seller list."),
    (1994, "book", "The Celestine Prophecy", "By James Redfield. No. 1 on The New York Times fiction best-seller list."),
    (1995, "book", "The Rainmaker", "By John Grisham. No. 1 on The New York Times fiction best-seller list."),
    (1996, "book", "How Stella Got Her Groove Back", "By Terry McMillan. No. 1 on The New York Times fiction best-seller list."),
    (1997, "book", "Pretend You Don't See Her", "By Mary Higgins Clark. No. 1 on The New York Times fiction best-seller list."),
    (1998, "book", "You Belong to Me", "By Mary Higgins Clark. No. 1 on The New York Times fiction best-seller list."),
    (1999, "book", "We'll Meet Again", "By Mary Higgins Clark. No. 1 on The New York Times fiction best-seller list."),
    (2000, "book", "Before I Say Good-Bye", "By Mary Higgins Clark. No. 1 on The New York Times fiction best-seller list."),
    (2001, "book", "On the Street Where You Live", "By Mary Higgins Clark. No. 1 on The New York Times fiction best-seller list."),
    (2002, "book", "The Shelters of Stone", "By Jean M. Auel. No. 1 on The New York Times fiction best-seller list."),
    (2003, "book", "Armageddon", "By Tim LaHaye and Jerry B. Jenkins. No. 1 on The New York Times fiction best-seller list."),
    (2004, "book", "The Da Vinci Code", "By Dan Brown. No. 1 on The New York Times fiction best-seller list."),
    (2005, "book", "True Believer", "By Nicholas Sparks. No. 1 on The New York Times fiction best-seller list."),
    (2006, "book", "Beach Road", "By James Patterson and Peter de Jonge. No. 1 on The New York Times fiction best-seller list."),
    (2007, "book", "Simple Genius", "By David Baldacci. No. 1 on The New York Times fiction best-seller list."),
    (2008, "book", "Sundays at Tiffany's", "By James Patterson and Gabrielle Charbonnet. No. 1 on The New York Times fiction best-seller list."),
    (2009, "book", "8th Confession", "By James Patterson and Maxine Paetro. No. 1 on The New York Times fiction best-seller list."),
    (2010, "book", "The 9th Judgment", "By James Patterson and Maxine Paetro. No. 1 on The New York Times fiction best-seller list."),
    (2011, "book", "The Sixth Man", "By David Baldacci. No. 1 on The New York Times fiction best-seller list."),
    (2012, "book", "Fifty Shades of Grey", "By E. L. James. No. 1 on The New York Times fiction best-seller list."),
    (2013, "book", "12th of Never", "By James Patterson and Maxine Paetro. No. 1 on The New York Times fiction best-seller list."),
    (2014, "book", "The Target", "By David Baldacci. No. 1 on The New York Times fiction best-seller list."),
    (2015, "book", "Gathering Prey", "By John Sandford. No. 1 on The New York Times fiction best-seller list."),
    (2016, "book", "Extreme Prey", "By John Sandford. No. 1 on The New York Times fiction best-seller list."),
    (2017, "book", "16th Seduction", "By James Patterson and Maxine Paetro. No. 1 on The New York Times fiction best-seller list."),
    (2018, "book", "The 17th Suspect", "By James Patterson and Maxine Paetro. No. 1 on The New York Times fiction best-seller list."),
    (2019, "book", "18th Abduction", "By James Patterson and Maxine Paetro. No. 1 on The New York Times fiction best-seller list."),
    (2020, "book", "Camino Winds", "By John Grisham. No. 1 on The New York Times fiction best-seller list."),
    (2021, "book", "Sooley", "By John Grisham. No. 1 on The New York Times fiction best-seller list."),
    (2022, "book", "It Ends with Us", "By Colleen Hoover. No. 1 on The New York Times fiction best-seller list."),
    (2023, "book", "The 23rd Midnight", "By James Patterson and Maxine Paetro. No. 1 on The New York Times fiction best-seller list."),
    (2024, "book", "King of Sloth", "By Ana Huang. No. 1 on The New York Times fiction best-seller list."),
    (2025, "book", "25 Alive", "By James Patterson and Maxine Paetro. No. 1 on The New York Times fiction best-seller list."),
    (2026, "book", "Theo of Golden", "By Allen Levi. No. 1 on The New York Times fiction best-seller list."),
    (1965, "tv", "Bonanza", "On NBC. Finishing the 1964-65 season as the top-rated show on U.S. TV."),
    (1966, "tv", "Bonanza", "On NBC. Finishing the 1965-66 season as the top-rated show on U.S. TV."),
    (1967, "tv", "Bonanza", "On NBC. Finishing the 1966-67 season as the top-rated show on U.S. TV."),
    (1968, "tv", "The Andy Griffith Show", "On CBS. Finishing the 1967-68 season as the top-rated show on U.S. TV."),
    (1969, "tv", "Rowan & Martin's Laugh-In", "On NBC. Finishing the 1968-69 season as the top-rated show on U.S. TV."),
    (1970, "tv", "Rowan & Martin's Laugh-In", "On NBC. Finishing the 1969-70 season as the top-rated show on U.S. TV."),
    (1971, "tv", "Marcus Welby, M.D.", "On ABC. Finishing the 1970-71 season as the top-rated show on U.S. TV."),
    (1972, "tv", "All in the Family", "On CBS. Finishing the 1971-72 season as the top-rated show on U.S. TV."),
    (1973, "tv", "All in the Family", "On CBS. Finishing the 1972-73 season as the top-rated show on U.S. TV."),
    (1974, "tv", "All in the Family", "On CBS. Finishing the 1973-74 season as the top-rated show on U.S. TV."),
    (1975, "tv", "All in the Family", "On CBS. Finishing the 1974-75 season as the top-rated show on U.S. TV."),
    (1976, "tv", "All in the Family", "On CBS. Finishing the 1975-76 season as the top-rated show on U.S. TV."),
    (1977, "tv", "Happy Days", "On ABC. Finishing the 1976-77 season as the top-rated show on U.S. TV."),
    (1978, "tv", "Laverne & Shirley", "On ABC. Finishing the 1977-78 season as the top-rated show on U.S. TV."),
    (1979, "tv", "Laverne & Shirley", "On ABC. Finishing the 1978-79 season as the top-rated show on U.S. TV."),
    (1980, "tv", "60 Minutes", "On CBS. Finishing the 1979-80 season as the top-rated show on U.S. TV."),
    (1981, "tv", "Dallas", "On CBS. Finishing the 1980-81 season as the top-rated show on U.S. TV."),
    (1982, "tv", "Dallas", "On CBS. Finishing the 1981-82 season as the top-rated show on U.S. TV."),
    (1983, "tv", "60 Minutes", "On CBS. Finishing the 1982-83 season as the top-rated show on U.S. TV."),
    (1984, "tv", "Dallas", "On CBS. Finishing the 1983-84 season as the top-rated show on U.S. TV."),
    (1985, "tv", "Dynasty", "On ABC. Finishing the 1984-85 season as the top-rated show on U.S. TV."),
    (1986, "tv", "The Cosby Show", "On NBC. Finishing the 1985-86 season as the top-rated show on U.S. TV."),
    (1987, "tv", "The Cosby Show", "On NBC. Finishing the 1986-87 season as the top-rated show on U.S. TV."),
    (1988, "tv", "The Cosby Show", "On NBC. Finishing the 1987-88 season as the top-rated show on U.S. TV."),
    (1989, "tv", "The Cosby Show", "On NBC. Finishing the 1988-89 season as the top-rated show on U.S. TV."),
    (1990, "tv", "The Cosby Show / Roseanne", "On NBC and ABC. Tied as the top-rated shows on U.S. TV as the 1989-90 season ends."),
    (1991, "tv", "Cheers", "On NBC. Finishing the 1990-91 season as the top-rated show on U.S. TV."),
    (1992, "tv", "60 Minutes", "On CBS. Finishing the 1991-92 season as the top-rated show on U.S. TV."),
    (1993, "tv", "60 Minutes", "On CBS. Finishing the 1992-93 season as the top-rated show on U.S. TV."),
    (1994, "tv", "60 Minutes", "On CBS. Finishing the 1993-94 season as the top-rated show on U.S. TV."),
    (1995, "tv", "Seinfeld", "On NBC. Finishing the 1994-95 season as the top-rated show on U.S. TV."),
    (1996, "tv", "ER", "On NBC. Finishing the 1995-96 season as the top-rated show on U.S. TV."),
    (1997, "tv", "ER", "On NBC. Finishing the 1996-97 season as the top-rated show on U.S. TV."),
    (1998, "tv", "Seinfeld", "On NBC. Finishing the 1997-98 season as the top-rated show on U.S. TV."),
    (1999, "tv", "ER", "On NBC. Finishing the 1998-99 season as the top-rated show on U.S. TV."),
    (2000, "tv", "Who Wants to Be a Millionaire", "On ABC. Finishing the 1999-2000 season as the top-rated show on U.S. TV."),
    (2001, "tv", "Survivor", "On CBS. Finishing the 2000-01 season as the top-rated show on U.S. TV."),
    (2002, "tv", "Friends", "On NBC. Finishing the 2001-02 season as the top-rated show on U.S. TV."),
    (2003, "tv", "CSI: Crime Scene Investigation", "On CBS. Finishing the 2002-03 season as the top-rated show on U.S. TV."),
    (2004, "tv", "CSI: Crime Scene Investigation", "On CBS. Finishing the 2003-04 season as the top-rated show on U.S. TV."),
    (2005, "tv", "CSI: Crime Scene Investigation", "On CBS. Finishing the 2004-05 season as the top-rated show on U.S. TV."),
    (2006, "tv", "American Idol", "On FOX. Finishing the 2005-06 season as the top-rated show on U.S. TV."),
    (2007, "tv", "American Idol", "On FOX. Finishing the 2006-07 season as the top-rated show on U.S. TV."),
    (2008, "tv", "American Idol", "On FOX. Finishing the 2007-08 season as the top-rated show on U.S. TV."),
    (2009, "tv", "American Idol", "On FOX. Finishing the 2008-09 season as the top-rated show on U.S. TV."),
    (2010, "tv", "American Idol", "On FOX. Finishing the 2009-10 season as the top-rated show on U.S. TV."),
    (2011, "tv", "American Idol", "On FOX. Finishing the 2010-11 season as the top-rated show on U.S. TV."),
    (2012, "tv", "Sunday Night Football", "On NBC. Finishing the 2011-12 season as the top-rated show on U.S. TV."),
    (2013, "tv", "NCIS", "On CBS. Finishing the 2012-13 season as the top-rated show on U.S. TV."),
    (2014, "tv", "Sunday Night Football / NCIS", "On NBC and CBS. Tied as the top-rated shows on U.S. TV as the 2013-14 season ends."),
    (2015, "tv", "Sunday Night Football", "On NBC. Finishing the 2014-15 season as the top-rated show on U.S. TV."),
    (2016, "tv", "NCIS", "On CBS. Finishing the 2015-16 season as the top-rated show on U.S. TV."),
    (2017, "tv", "The Big Bang Theory", "On CBS. Finishing the 2016-17 season as the top-rated show on U.S. TV."),
    (2018, "tv", "The Big Bang Theory", "On CBS. Finishing the 2017-18 season as the top-rated show on U.S. TV."),
    (2019, "tv", "Sunday Night Football", "On NBC. Finishing the 2018-19 season as the top-rated show on U.S. TV."),
    (2020, "tv", "Sunday Night Football", "On NBC. Finishing the 2019-20 season as the top-rated show on U.S. TV."),
    (2021, "tv", "Sunday Night Football", "On NBC. Finishing the 2020-21 season as the top-rated show on U.S. TV."),
    (2022, "tv", "Sunday Night Football", "On NBC. Finishing the 2021-22 season as the top-rated show on U.S. TV."),
    (2023, "tv", "Sunday Night Football", "On NBC. Finishing the 2022-23 season as the top-rated show on U.S. TV."),
    (2024, "tv", "Sunday Night Football", "On NBC. Finishing the 2023-24 season as the top-rated show on U.S. TV."),
    (2025, "tv", "Sunday Night Football", "On NBC. Finishing the 2024-25 season as the top-rated show on U.S. TV."),
    (2026, "tv", "Sunday Night Football", "On NBC. Finishing the 2025-26 season as the top-rated show on U.S. TV."),
]

SEP_7 = [
    (1191, "event", "Battle of Arsuf", "Richard the Lionheart defeats Saladin at the Battle of Arsuf during the Third Crusade."),
    (1228, "event", "Sixth Crusade Begins", "Emperor Frederick II lands at Acre, starting the Sixth Crusade."),
    (1303, "event", "Pope Boniface Seized", "Agents of King Philip IV of France take Pope Boniface VIII prisoner."),
    (1533, "born", "Queen Elizabeth I", "England's Virgin Queen is born at Greenwich Palace."),
    (1565, "event", "Great Siege of Malta", "Spain's \"great relief\" force arrives to help break the Great Siege of Malta."),
    (1630, "event", "Boston Is Named", "The Puritan settlement of Trimountaine is renamed Boston."),
    (1695, "event", "Henry Every's Raid", "Pirate Henry Every seizes the treasure ship Ganj-i-Sawai, one of history's richest raids."),
    (1707, "born", "Comte de Buffon", "French naturalist who inspired generations of biologists."),
    (1726, "born", "Francois-Andre Philidor", "The best chess player of his era, and an opera composer."),
    (1776, "event", "The Turtle Attacks", "The Turtle makes history's first submarine attack, targeting HMS Eagle in New York Harbor."),
    (1812, "event", "Battle of Borodino", "Napoleon's army fights the Russians at Borodino, the bloodiest battle of the Napoleonic Wars."),
    (1813, "event", "Uncle Sam", "The nickname \"Uncle Sam\" for the United States first appears in print, in the Troy Post."),
    (1815, "born", "John McDouall Stuart", "Explorer who crossed Australia from south to north."),
    (1822, "event", "Brazil's Independence", "Prince Pedro declares Brazil's independence from Portugal."),
    (1829, "born", "August Kekule", "Chemist who discovered the ring shape of benzene."),
    (1855, "born", "William Friese-Greene", "A pioneer of motion picture cameras. Born in Bristol."),
    (1856, "event", "Saimaa Canal Opens", "Finland's Saimaa Canal opens, linking Lake Saimaa to the Gulf of Finland."),
    (1860, "event", "Garibaldi Enters Naples", "Giuseppe Garibaldi enters Naples on his campaign to unify Italy."),
    (1860, "born", "Grandma Moses", "Began painting in her late 70s and became a famous folk artist."),
    (1867, "born", "J. P. Morgan Jr.", "Banker and heir to the Morgan fortune."),
    (1876, "event", "The Northfield Raid", "Jesse James's gang tries to rob a bank in Northfield, Minnesota, but armed townsfolk drive them off."),
    (1887, "born", "Edith Sitwell", "Eccentric English poet. Born in Scarborough."),
    (1901, "event", "The Boxer Protocol", "The Boxer Protocol is signed, ending the Boxer Rebellion in China."),
    (1906, "event", "Santos-Dumont Flies", "Alberto Santos-Dumont flies his 14-bis airplane for the first time, near Paris."),
    (1907, "event", "Lusitania Sets Sail", "The Cunard liner Lusitania sets sail from Liverpool to New York on her maiden voyage."),
    (1908, "born", "Michael DeBakey", "Heart surgery pioneer. Born in Lake Charles, Louisiana."),
    (1909, "born", "Elia Kazan", "Director of On the Waterfront and A Streetcar Named Desire."),
    (1911, "event", "Apollinaire Jailed", "Poet Guillaume Apollinaire is jailed on suspicion of stealing the Mona Lisa. He was innocent."),
    (1912, "born", "David Packard", "Co-founder of Hewlett-Packard. Born in Pueblo, Colorado."),
    (1914, "born", "James Van Allen", "Discoverer of Earth's Van Allen radiation belts. Born in Iowa."),
    (1917, "born", "Jacob Lawrence", "Painter of the celebrated Migration Series."),
    (1921, "event", "First Miss America", "Atlantic City hosts the first Miss America Pageant."),
    (1923, "event", "Interpol Founded", "The International Criminal Police Commission, today known as Interpol, is founded."),
    (1923, "born", "Peter Lawford", "Actor and member of the Rat Pack. Born in London."),
    (1925, "born", "Laura Ashley", "Designer famous for floral prints. Born in Wales."),
    (1926, "born", "Don Messick", "The original voice of Scooby-Doo. Born in Buffalo, New York."),
    (1927, "event", "Electronic Television", "Philo Farnsworth transmits the first image with an all-electronic television system."),
    (1927, "born", "Eric Hill", "Author and illustrator of the Spot the dog books. Born in London."),
    (1930, "born", "Sonny Rollins", "Legendary jazz tenor saxophonist. Born in New York City."),
    (1930, "born", "King Baudouin", "King of the Belgians for 42 years."),
    (1936, "event", "Last Tasmanian Tiger", "The last known thylacine, the Tasmanian tiger, dies at the Hobart Zoo."),
    (1936, "born", "Buddy Holly", "Rock and roll pioneer behind \"Peggy Sue\". Born in Lubbock, Texas."),
    (1940, "event", "The Blitz Begins", "The Blitz begins: Germany's air force starts 57 straight nights of bombing on London."),
    (1940, "born", "Dario Argento", "Italian master of horror films. Born in Rome."),
    (1943, "born", "Gloria Gaynor", "Singer of the anthem \"I Will Survive\". Born in Newark, New Jersey."),
    (1945, "event", "Wake Island Surrender", "Japanese forces on Wake Island surrender to U.S. Marines."),
    (1945, "event", "Berlin Victory Parade", "The Allies hold a victory parade in Berlin to mark the end of World War II."),
    (1950, "born", "Julie Kavner", "The voice of Marge Simpson. Born in Los Angeles."),
    (1951, "born", "Chrissie Hynde", "Founder and frontwoman of The Pretenders. Born in Akron, Ohio."),
    (1953, "event", "Khrushchev Takes Over", "Nikita Khrushchev becomes leader of the Soviet Communist Party."),
    (1954, "born", "Corbin Bernsen", "Star of L.A. Law and Major League. Born in Los Angeles."),
    (1954, "born", "Michael Emerson", "Ben Linus on the TV series Lost. Born in Iowa."),
    (1956, "born", "Diane Warren", "Songwriter of \"I Don't Want to Miss a Thing\". Born in California."),
    (1963, "event", "Football Hall of Fame", "The Pro Football Hall of Fame opens in Canton, Ohio, with 17 charter members."),
    (1964, "born", "Eazy-E", "Rapper who co-founded N.W.A. Born in Compton, California."),
    (1967, "born", "Leslie Jones", "Comedian and Saturday Night Live star. Born in Memphis."),
    (1977, "event", "Panama Canal Treaties", "The U.S. and Panama sign treaties to hand the Panama Canal over to Panama."),
    (1978, "died", "Keith Moon", "The Who's legendary wild-man drummer dies in London at age 32."),
    (1979, "event", "ESPN Launches", "ESPN launches as a 24-hour cable network devoted to sports."),
    (1979, "event", "Chrysler Seeks a Bailout", "Chrysler asks the U.S. government for $1.5 billion to stave off bankruptcy."),
    (1986, "event", "Desmond Tutu", "Desmond Tutu becomes the first Black Archbishop of Cape Town."),
    (1987, "born", "Evan Rachel Wood", "Star of Westworld and Thirteen. Born in Raleigh, North Carolina."),
    (1995, "event", "Endeavour Launches", "Space Shuttle Endeavour launches on mission STS-69."),
    (1997, "event", "F-22 Raptor Flies", "The F-22 Raptor stealth fighter makes its first flight."),
    (1999, "born", "Gracie Abrams", "Singer-songwriter of \"I Love You, I'm Sorry\". Born in Los Angeles."),
    (2003, "died", "Warren Zevon", "The singer of \"Werewolves of London\" dies at 56."),
    (2005, "event", "Egypt Votes", "Egypt holds its first presidential election with more than one candidate."),
    (2021, "event", "Bitcoin Legal Tender", "El Salvador becomes the first country to make Bitcoin legal tender."),
    (1965, "song", "Help!", "By The Beatles. No. 1 on the Billboard Hot 100."),
    (1966, "song", "You Can't Hurry Love", "By The Supremes. No. 1 on the Billboard Hot 100."),
    (1967, "song", "Ode to Billie Joe", "By Bobbie Gentry. No. 1 on the Billboard Hot 100."),
    (1968, "song", "People Got to Be Free", "By The Rascals. No. 1 on the Billboard Hot 100."),
    (1969, "song", "Honky Tonk Women", "By The Rolling Stones. No. 1 on the Billboard Hot 100."),
    (1970, "song", "War", "By Edwin Starr. No. 1 on the Billboard Hot 100."),
    (1971, "song", "Go Away Little Girl", "By Donny Osmond. No. 1 on the Billboard Hot 100."),
    (1972, "song", "Alone Again (Naturally)", "By Gilbert O'Sullivan. No. 1 on the Billboard Hot 100."),
    (1973, "song", "Let's Get It On", "By Marvin Gaye. No. 1 on the Billboard Hot 100."),
    (1974, "song", "(You're) Having My Baby", "By Paul Anka and Odia Coates. No. 1 on the Billboard Hot 100."),
    (1975, "song", "Rhinestone Cowboy", "By Glen Campbell. No. 1 on the Billboard Hot 100."),
    (1976, "song", "(Shake, Shake, Shake) Shake Your Booty", "By KC and the Sunshine Band. No. 1 on the Billboard Hot 100."),
    (1977, "song", "Best of My Love", "By The Emotions. No. 1 on the Billboard Hot 100."),
    (1978, "song", "Boogie Oogie Oogie", "By A Taste of Honey. No. 1 on the Billboard Hot 100."),
    (1979, "song", "My Sharona", "By The Knack. No. 1 on the Billboard Hot 100."),
    (1980, "song", "Upside Down", "By Diana Ross. No. 1 on the Billboard Hot 100."),
    (1981, "song", "Endless Love", "By Diana Ross and Lionel Richie. No. 1 on the Billboard Hot 100."),
    (1982, "song", "Hard to Say I'm Sorry", "By Chicago. No. 1 on the Billboard Hot 100."),
    (1983, "song", "Maniac", "By Michael Sembello. No. 1 on the Billboard Hot 100."),
    (1984, "song", "What's Love Got to Do with It", "By Tina Turner. No. 1 on the Billboard Hot 100."),
    (1985, "song", "St. Elmo's Fire (Man in Motion)", "By John Parr. No. 1 on the Billboard Hot 100."),
    (1986, "song", "Take My Breath Away", "By Berlin. No. 1 on the Billboard Hot 100."),
    (1987, "song", "La Bamba", "By Los Lobos. No. 1 on the Billboard Hot 100."),
    (1988, "song", "Sweet Child o' Mine", "By Guns N' Roses. No. 1 on the Billboard Hot 100."),
    (1989, "song", "Hangin' Tough", "By New Kids on the Block. No. 1 on the Billboard Hot 100."),
    (1990, "song", "Blaze of Glory", "By Jon Bon Jovi. No. 1 on the Billboard Hot 100."),
    (1991, "song", "(Everything I Do) I Do It for You", "By Bryan Adams. No. 1 on the Billboard Hot 100."),
    (1992, "song", "End of the Road", "By Boyz II Men. No. 1 on the Billboard Hot 100."),
    (1993, "song", "Dreamlover", "By Mariah Carey. No. 1 on the Billboard Hot 100."),
    (1994, "song", "I'll Make Love to You", "By Boyz II Men. No. 1 on the Billboard Hot 100."),
    (1995, "song", "Gangsta's Paradise", "By Coolio featuring L.V.. No. 1 on the Billboard Hot 100."),
    (1996, "song", "Macarena (Bayside Boys Mix)", "By Los del Rio. No. 1 on the Billboard Hot 100."),
    (1997, "song", "Honey", "By Mariah Carey. No. 1 on the Billboard Hot 100."),
    (1998, "song", "I Don't Want to Miss a Thing", "By Aerosmith. No. 1 on the Billboard Hot 100."),
    (1999, "song", "Bailamos", "By Enrique Iglesias. No. 1 on the Billboard Hot 100."),
    (2000, "song", "Doesn't Really Matter", "By Janet Jackson. No. 1 on the Billboard Hot 100."),
    (2001, "song", "I'm Real (Murder Remix)", "By Jennifer Lopez featuring Ja Rule. No. 1 on the Billboard Hot 100."),
    (2002, "song", "Dilemma", "By Nelly featuring Kelly Rowland. No. 1 on the Billboard Hot 100."),
    (2003, "song", "Shake Ya Tailfeather", "By Nelly, P. Diddy and Murphy Lee. No. 1 on the Billboard Hot 100."),
    (2004, "song", "Goodies", "By Ciara featuring Petey Pablo. No. 1 on the Billboard Hot 100."),
    (2005, "song", "We Belong Together", "By Mariah Carey. No. 1 on the Billboard Hot 100."),
    (2006, "song", "SexyBack", "By Justin Timberlake. No. 1 on the Billboard Hot 100."),
    (2007, "song", "Big Girls Don't Cry", "By Fergie. No. 1 on the Billboard Hot 100."),
    (2008, "song", "Whatever You Like", "By T.I.. No. 1 on the Billboard Hot 100."),
    (2009, "song", "I Gotta Feeling", "By The Black Eyed Peas. No. 1 on the Billboard Hot 100."),
    (2010, "song", "Love the Way You Lie", "By Eminem featuring Rihanna. No. 1 on the Billboard Hot 100."),
    (2011, "song", "Moves Like Jagger", "By Maroon 5 featuring Christina Aguilera. No. 1 on the Billboard Hot 100."),
    (2012, "song", "We Are Never Ever Getting Back Together", "By Taylor Swift. No. 1 on the Billboard Hot 100."),
    (2013, "song", "Blurred Lines", "By Robin Thicke featuring T.I. and Pharrell. No. 1 on the Billboard Hot 100."),
    (2014, "song", "Shake It Off", "By Taylor Swift. No. 1 on the Billboard Hot 100."),
    (2015, "song", "Can't Feel My Face", "By The Weeknd. No. 1 on the Billboard Hot 100."),
    (2016, "song", "Closer", "By The Chainsmokers featuring Halsey. No. 1 on the Billboard Hot 100."),
    (2017, "song", "Despacito", "By Luis Fonsi and Daddy Yankee featuring Justin Bieber. No. 1 on the Billboard Hot 100."),
    (2018, "song", "In My Feelings", "By Drake. No. 1 on the Billboard Hot 100."),
    (2019, "song", "Truth Hurts", "By Lizzo. No. 1 on the Billboard Hot 100."),
    (2020, "song", "Dynamite", "By BTS. No. 1 on the Billboard Hot 100."),
    (2021, "song", "Butter", "By BTS. No. 1 on the Billboard Hot 100."),
    (2022, "song", "As It Was", "By Harry Styles. No. 1 on the Billboard Hot 100."),
    (2023, "song", "I Remember Everything", "By Zach Bryan featuring Kacey Musgraves. No. 1 on the Billboard Hot 100."),
    (2024, "song", "A Bar Song (Tipsy)", "By Shaboozey. No. 1 on the Billboard Hot 100."),
    (2025, "song", "Golden", "By Huntrix of KPop Demon Hunters. No. 1 on the Billboard Hot 100."),
    (2026, "song", "Choosin' Texas", "By Ella Langley. No. 1 on the Billboard Hot 100."),
    (1965, "movie", "The Sound of Music", "The No. 1 movie at the U.S. box office."),
    (1966, "movie", "How to Steal a Million", "The No. 1 movie at the U.S. box office."),
    (1967, "movie", "In the Heat of the Night", "The No. 1 movie at the U.S. box office."),
    (1968, "movie", "2001: A Space Odyssey", "The No. 1 movie at the U.S. box office."),
    (1969, "movie", "Daddy's Gone-A-Hunting", "The No. 1 movie at the U.S. box office."),
    (1970, "movie", "On a Clear Day You Can See Forever", "The No. 1 movie at the U.S. box office."),
    (1971, "movie", "Sweet Sweetback's Baadasssss Song", "The No. 1 movie at the U.S. box office."),
    (1972, "movie", "The Godfather", "The No. 1 movie at the U.S. box office."),
    (1973, "movie", "Lady Kung Fu", "The No. 1 movie at the U.S. box office."),
    (1974, "movie", "That's Entertainment!", "The No. 1 movie at the U.S. box office."),
    (1975, "movie", "Jaws", "The No. 1 movie at the U.S. box office."),
    (1976, "movie", "Survive!", "The No. 1 movie at the U.S. box office."),
    (1977, "movie", "Star Wars", "The No. 1 movie at the U.S. box office."),
    (1978, "movie", "Animal House", "The No. 1 movie at the U.S. box office."),
    (1979, "movie", "North Dallas Forty", "The No. 1 movie at the U.S. box office."),
    (1980, "movie", "Smokey and the Bandit II", "The No. 1 movie at the U.S. box office."),
    (1981, "movie", "Raiders of the Lost Ark", "The No. 1 movie at the U.S. box office."),
    (1982, "movie", "E.T. the Extra-Terrestrial", "The No. 1 movie at the U.S. box office."),
    (1983, "movie", "Mr. Mom", "The No. 1 movie at the U.S. box office."),
    (1984, "movie", "Tightrope", "The No. 1 movie at the U.S. box office."),
    (1985, "movie", "Back to the Future", "The No. 1 movie at the U.S. box office."),
    (1986, "movie", "Stand by Me", "The No. 1 movie at the U.S. box office."),
    (1987, "movie", "Stakeout", "The No. 1 movie at the U.S. box office."),
    (1988, "movie", "Moon over Parador", "The No. 1 movie at the U.S. box office."),
    (1989, "movie", "Uncle Buck", "The No. 1 movie at the U.S. box office."),
    (1990, "movie", "Ghost", "The No. 1 movie at the U.S. box office."),
    (1991, "movie", "Dead Again", "The No. 1 movie at the U.S. box office."),
    (1992, "movie", "Honeymoon in Vegas", "The No. 1 movie at the U.S. box office."),
    (1993, "movie", "The Fugitive", "The No. 1 movie at the U.S. box office."),
    (1994, "movie", "Forrest Gump", "The No. 1 movie at the U.S. box office."),
    (1995, "movie", "To Wong Foo, Thanks for Everything! Julie Newmar", "The No. 1 movie at the U.S. box office."),
    (1996, "movie", "Bulletproof", "The No. 1 movie at the U.S. box office."),
    (1997, "movie", "Fire Down Below", "The No. 1 movie at the U.S. box office."),
    (1998, "movie", "Rounders", "The No. 1 movie at the U.S. box office."),
    (1999, "movie", "Stigmata", "The No. 1 movie at the U.S. box office."),
    (2000, "movie", "The Watcher", "The No. 1 movie at the U.S. box office."),
    (2001, "movie", "The Musketeer", "The No. 1 movie at the U.S. box office."),
    (2002, "movie", "Swimfan", "The No. 1 movie at the U.S. box office."),
    (2003, "movie", "Dickie Roberts: Former Child Star", "The No. 1 movie at the U.S. box office."),
    (2004, "movie", "Resident Evil: Apocalypse", "The No. 1 movie at the U.S. box office."),
    (2005, "movie", "The Exorcism of Emily Rose", "The No. 1 movie at the U.S. box office."),
    (2006, "movie", "The Covenant", "The No. 1 movie at the U.S. box office."),
    (2007, "movie", "3:10 to Yuma", "The No. 1 movie at the U.S. box office."),
    (2008, "movie", "Bangkok Dangerous", "The No. 1 movie at the U.S. box office."),
    (2009, "movie", "I Can Do Bad All by Myself", "The No. 1 movie at the U.S. box office."),
    (2010, "movie", "Resident Evil: Afterlife", "The No. 1 movie at the U.S. box office."),
    (2011, "movie", "Contagion", "The No. 1 movie at the U.S. box office."),
    (2012, "movie", "The Possession", "The No. 1 movie at the U.S. box office."),
    (2013, "movie", "Riddick", "The No. 1 movie at the U.S. box office."),
    (2014, "movie", "Guardians of the Galaxy", "The No. 1 movie at the U.S. box office."),
    (2015, "movie", "The Perfect Guy", "The No. 1 movie at the U.S. box office."),
    (2016, "movie", "Sully", "The No. 1 movie at the U.S. box office."),
    (2017, "movie", "It", "The No. 1 movie at the U.S. box office."),
    (2018, "movie", "The Nun", "The No. 1 movie at the U.S. box office."),
    (2019, "movie", "It Chapter Two", "The No. 1 movie at the U.S. box office."),
    (2020, "movie", "Tenet", "The No. 1 movie at the U.S. box office."),
    (2021, "movie", "Shang-Chi and the Legend of the Ten Rings", "The No. 1 movie at the U.S. box office."),
    (2022, "movie", "Barbarian", "The No. 1 movie at the U.S. box office."),
    (2023, "movie", "The Nun II", "The No. 1 movie at the U.S. box office."),
    (2024, "movie", "Beetlejuice Beetlejuice", "The No. 1 movie at the U.S. box office."),
    (2025, "movie", "The Conjuring: Last Rites", "The No. 1 movie at the U.S. box office."),
    (2026, "movie", "Practical Magic 2", "The No. 1 movie at the U.S. box office."),
    (1965, "book", "The Source", "By James Michener. No. 1 on The New York Times fiction best-seller list."),
    (1966, "book", "Valley of the Dolls", "By Jacqueline Susann. No. 1 on The New York Times fiction best-seller list."),
    (1967, "book", "The Arrangement", "By Elia Kazan. No. 1 on The New York Times fiction best-seller list."),
    (1968, "book", "Airport", "By Arthur Hailey. No. 1 on The New York Times fiction best-seller list."),
    (1969, "book", "The Love Machine", "By Jacqueline Susann. No. 1 on The New York Times fiction best-seller list."),
    (1970, "book", "Love Story", "By Erich Segal. No. 1 on The New York Times fiction best-seller list."),
    (1971, "book", "The Exorcist", "By William Peter Blatty. No. 1 on The New York Times fiction best-seller list."),
    (1972, "book", "Jonathan Livingston Seagull", "By Richard Bach. No. 1 on The New York Times fiction best-seller list."),
    (1973, "book", "Breakfast of Champions", "By Kurt Vonnegut. No. 1 on The New York Times fiction best-seller list."),
    (1974, "book", "Tinker Tailor Soldier Spy", "By John le Carre. No. 1 on The New York Times fiction best-seller list."),
    (1975, "book", "Ragtime", "By E. L. Doctorow. No. 1 on The New York Times fiction best-seller list."),
    (1976, "book", "Trinity", "By Leon Uris. No. 1 on The New York Times fiction best-seller list."),
    (1977, "book", "The Thorn Birds", "By Colleen McCullough. No. 1 on The New York Times fiction best-seller list."),
    (1978, "book", "No List This Week", "No New York Times best-seller list is printed: a newspaper strike has shut down the paper."),
    (1979, "book", "Sophie's Choice", "By William Styron. No. 1 on The New York Times fiction best-seller list."),
    (1980, "book", "Rage of Angels", "By Sidney Sheldon. No. 1 on The New York Times fiction best-seller list."),
    (1981, "book", "Cujo", "By Stephen King. No. 1 on The New York Times fiction best-seller list."),
    (1982, "book", "Different Seasons", "By Stephen King. No. 1 on The New York Times fiction best-seller list."),
    (1983, "book", "The Name of the Rose", "By Umberto Eco. No. 1 on The New York Times fiction best-seller list."),
    (1984, "book", "First Among Equals", "By Jeffrey Archer. No. 1 on The New York Times fiction best-seller list."),
    (1985, "book", "Lucky", "By Jackie Collins. No. 1 on The New York Times fiction best-seller list."),
    (1986, "book", "Red Storm Rising", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (1987, "book", "Presumed Innocent", "By Scott Turow. No. 1 on The New York Times fiction best-seller list."),
    (1988, "book", "The Cardinal of the Kremlin", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (1989, "book", "Clear and Present Danger", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (1990, "book", "Memories of Midnight", "By Sidney Sheldon. No. 1 on The New York Times fiction best-seller list."),
    (1991, "book", "The Sum of All Fears", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (1992, "book", "Gerald's Game", "By Stephen King. No. 1 on The New York Times fiction best-seller list."),
    (1993, "book", "Without Remorse", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (1994, "book", "Debt of Honor", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (1995, "book", "From Potter's Field", "By Patricia Cornwell. No. 1 on The New York Times fiction best-seller list."),
    (1996, "book", "Executive Orders", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (1997, "book", "Cold Mountain", "By Charles Frazier. No. 1 on The New York Times fiction best-seller list."),
    (1998, "book", "Rainbow Six", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (1999, "book", "Black Notice", "By Patricia Cornwell. No. 1 on The New York Times fiction best-seller list."),
    (2000, "book", "Winter Solstice", "By Rosamunde Pilcher. No. 1 on The New York Times fiction best-seller list."),
    (2001, "book", "Valhalla Rising", "By Clive Cussler. No. 1 on The New York Times fiction best-seller list."),
    (2002, "book", "Red Rabbit", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (2003, "book", "The Teeth of the Tiger", "By Tom Clancy. No. 1 on The New York Times fiction best-seller list."),
    (2004, "book", "The Da Vinci Code", "By Dan Brown. No. 1 on The New York Times fiction best-seller list."),
    (2005, "book", "Chill Factor", "By Sandra Brown. No. 1 on The New York Times fiction best-seller list."),
    (2006, "book", "Judge and Jury", "By James Patterson and Andrew Gross. No. 1 on The New York Times fiction best-seller list."),
    (2007, "book", "A Thousand Splendid Suns", "By Khaled Hosseini. No. 1 on The New York Times fiction best-seller list."),
    (2008, "book", "The Force Unleashed", "By Sean Williams. No. 1 on The New York Times fiction best-seller list."),
    (2009, "book", "South of Broad", "By Pat Conroy. No. 1 on The New York Times fiction best-seller list."),
    (2010, "book", "The Postcard Killers", "By James Patterson and Liza Marklund. No. 1 on The New York Times fiction best-seller list."),
    (2011, "book", "The Omen Machine", "By Terry Goodkind. No. 1 on The New York Times fiction best-seller list."),
    (2012, "book", "Fifty Shades of Grey", "By E. L. James. No. 1 on The New York Times fiction best-seller list."),
    (2013, "book", "The Cuckoo's Calling", "By Robert Galbraith (J. K. Rowling). No. 1 on The New York Times fiction best-seller list."),
    (2014, "book", "Outlander", "By Diana Gabaldon. No. 1 on The New York Times fiction best-seller list."),
    (2015, "book", "Friction", "By Sandra Brown. No. 1 on The New York Times fiction best-seller list."),
    (2016, "book", "The Girl on the Train", "By Paula Hawkins. No. 1 on The New York Times fiction best-seller list."),
    (2017, "book", "Seeing Red", "By Sandra Brown. No. 1 on The New York Times fiction best-seller list."),
    (2018, "book", "Crazy Rich Asians", "By Kevin Kwan. No. 1 on The New York Times fiction best-seller list."),
    (2019, "book", "Where the Crawdads Sing", "By Delia Owens. No. 1 on The New York Times fiction best-seller list."),
    (2020, "book", "Royal", "By Danielle Steel. No. 1 on The New York Times fiction best-seller list."),
    (2021, "book", "Bloodless", "By Douglas Preston and Lincoln Child. No. 1 on The New York Times fiction best-seller list."),
    (2022, "book", "Where the Crawdads Sing", "By Delia Owens. No. 1 on The New York Times fiction best-seller list."),
    (2023, "book", "Tom Lake", "By Ann Patchett. No. 1 on The New York Times fiction best-seller list."),
    (2024, "book", "It Ends with Us", "By Colleen Hoover. No. 1 on The New York Times fiction best-seller list."),
    (2025, "book", "Quicksilver", "By Callie Hart. No. 1 on The New York Times fiction best-seller list."),
    (2026, "book", "Theo of Golden", "By Allen Levi. No. 1 on The New York Times fiction best-seller list."),
    (1965, "tv", "Bonanza", "On NBC. The reigning top-rated show on U.S. TV after winning the 1964-65 season."),
    (1966, "tv", "Bonanza", "On NBC. The reigning top-rated show on U.S. TV after winning the 1965-66 season."),
    (1967, "tv", "Bonanza", "On NBC. The reigning top-rated show on U.S. TV after winning the 1966-67 season."),
    (1968, "tv", "The Andy Griffith Show", "On CBS. The reigning top-rated show on U.S. TV after winning the 1967-68 season."),
    (1969, "tv", "Rowan & Martin's Laugh-In", "On NBC. The reigning top-rated show on U.S. TV after winning the 1968-69 season."),
    (1970, "tv", "Rowan & Martin's Laugh-In", "On NBC. The reigning top-rated show on U.S. TV after winning the 1969-70 season."),
    (1971, "tv", "Marcus Welby, M.D.", "On ABC. The reigning top-rated show on U.S. TV after winning the 1970-71 season."),
    (1972, "tv", "All in the Family", "On CBS. The reigning top-rated show on U.S. TV after winning the 1971-72 season."),
    (1973, "tv", "All in the Family", "On CBS. The reigning top-rated show on U.S. TV after winning the 1972-73 season."),
    (1974, "tv", "All in the Family", "On CBS. The reigning top-rated show on U.S. TV after winning the 1973-74 season."),
    (1975, "tv", "All in the Family", "On CBS. The reigning top-rated show on U.S. TV after winning the 1974-75 season."),
    (1976, "tv", "All in the Family", "On CBS. The reigning top-rated show on U.S. TV after winning the 1975-76 season."),
    (1977, "tv", "Happy Days", "On ABC. The reigning top-rated show on U.S. TV after winning the 1976-77 season."),
    (1978, "tv", "Laverne & Shirley", "On ABC. The reigning top-rated show on U.S. TV after winning the 1977-78 season."),
    (1979, "tv", "Laverne & Shirley", "On ABC. The reigning top-rated show on U.S. TV after winning the 1978-79 season."),
    (1980, "tv", "60 Minutes", "On CBS. The reigning top-rated show on U.S. TV after winning the 1979-80 season."),
    (1981, "tv", "Dallas", "On CBS. The reigning top-rated show on U.S. TV after winning the 1980-81 season."),
    (1982, "tv", "Dallas", "On CBS. The reigning top-rated show on U.S. TV after winning the 1981-82 season."),
    (1983, "tv", "60 Minutes", "On CBS. The reigning top-rated show on U.S. TV after winning the 1982-83 season."),
    (1984, "tv", "Dallas", "On CBS. The reigning top-rated show on U.S. TV after winning the 1983-84 season."),
    (1985, "tv", "Dynasty", "On ABC. The reigning top-rated show on U.S. TV after winning the 1984-85 season."),
    (1986, "tv", "The Cosby Show", "On NBC. The reigning top-rated show on U.S. TV after winning the 1985-86 season."),
    (1987, "tv", "The Cosby Show", "On NBC. The reigning top-rated show on U.S. TV after winning the 1986-87 season."),
    (1988, "tv", "The Cosby Show", "On NBC. The reigning top-rated show on U.S. TV after winning the 1987-88 season."),
    (1989, "tv", "The Cosby Show", "On NBC. The reigning top-rated show on U.S. TV after winning the 1988-89 season."),
    (1990, "tv", "The Cosby Show / Roseanne", "On NBC and ABC. Tied as the top-rated shows on U.S. TV for the 1989-90 season just ended."),
    (1991, "tv", "Cheers", "On NBC. The reigning top-rated show on U.S. TV after winning the 1990-91 season."),
    (1992, "tv", "60 Minutes", "On CBS. The reigning top-rated show on U.S. TV after winning the 1991-92 season."),
    (1993, "tv", "60 Minutes", "On CBS. The reigning top-rated show on U.S. TV after winning the 1992-93 season."),
    (1994, "tv", "60 Minutes", "On CBS. The reigning top-rated show on U.S. TV after winning the 1993-94 season."),
    (1995, "tv", "Seinfeld", "On NBC. The reigning top-rated show on U.S. TV after winning the 1994-95 season."),
    (1996, "tv", "ER", "On NBC. The reigning top-rated show on U.S. TV after winning the 1995-96 season."),
    (1997, "tv", "ER", "On NBC. The reigning top-rated show on U.S. TV after winning the 1996-97 season."),
    (1998, "tv", "Seinfeld", "On NBC. The reigning top-rated show on U.S. TV after winning the 1997-98 season."),
    (1999, "tv", "ER", "On NBC. The reigning top-rated show on U.S. TV after winning the 1998-99 season."),
    (2000, "tv", "Who Wants to Be a Millionaire", "On ABC. The reigning top-rated show on U.S. TV after winning the 1999-2000 season."),
    (2001, "tv", "Survivor", "On CBS. The reigning top-rated show on U.S. TV after winning the 2000-01 season."),
    (2002, "tv", "Friends", "On NBC. The reigning top-rated show on U.S. TV after winning the 2001-02 season."),
    (2003, "tv", "CSI: Crime Scene Investigation", "On CBS. The reigning top-rated show on U.S. TV after winning the 2002-03 season."),
    (2004, "tv", "CSI: Crime Scene Investigation", "On CBS. The reigning top-rated show on U.S. TV after winning the 2003-04 season."),
    (2005, "tv", "CSI: Crime Scene Investigation", "On CBS. The reigning top-rated show on U.S. TV after winning the 2004-05 season."),
    (2006, "tv", "American Idol", "On FOX. The reigning top-rated show on U.S. TV after winning the 2005-06 season."),
    (2007, "tv", "American Idol", "On FOX. The reigning top-rated show on U.S. TV after winning the 2006-07 season."),
    (2008, "tv", "American Idol", "On FOX. The reigning top-rated show on U.S. TV after winning the 2007-08 season."),
    (2009, "tv", "American Idol", "On FOX. The reigning top-rated show on U.S. TV after winning the 2008-09 season."),
    (2010, "tv", "American Idol", "On FOX. The reigning top-rated show on U.S. TV after winning the 2009-10 season."),
    (2011, "tv", "American Idol", "On FOX. The reigning top-rated show on U.S. TV after winning the 2010-11 season."),
    (2012, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2011-12 season."),
    (2013, "tv", "NCIS", "On CBS. The reigning top-rated show on U.S. TV after winning the 2012-13 season."),
    (2014, "tv", "Sunday Night Football / NCIS", "On NBC and CBS. Tied as the top-rated shows on U.S. TV for the 2013-14 season just ended."),
    (2015, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2014-15 season."),
    (2016, "tv", "NCIS", "On CBS. The reigning top-rated show on U.S. TV after winning the 2015-16 season."),
    (2017, "tv", "The Big Bang Theory", "On CBS. The reigning top-rated show on U.S. TV after winning the 2016-17 season."),
    (2018, "tv", "The Big Bang Theory", "On CBS. The reigning top-rated show on U.S. TV after winning the 2017-18 season."),
    (2019, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2018-19 season."),
    (2020, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2019-20 season."),
    (2021, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2020-21 season."),
    (2022, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2021-22 season."),
    (2023, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2022-23 season."),
    (2024, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2023-24 season."),
    (2025, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2024-25 season."),
    (2026, "tv", "Sunday Night Football", "On NBC. The reigning top-rated show on U.S. TV after winning the 2025-26 season."),
]

# Soft seasonal palette: spring blossom for May, autumn rust for September.
DATES = {
    "may21": {"label": "MAY 21", "facts": MAY_21, "bg": "#f2a7bd", "fg": "#4a1a2c"},
    "sep7": {"label": "SEP 7", "facts": SEP_7, "bg": "#a9542e", "fg": "#fbecd3"},
}

# The color of each kind's name line, matching its icon.
KINDS = {
    "event": ("#f3e3c3", EVENT_ICON, EVENT_ICON_2X),
    "born": ("#f6d6b8", BORN_ICON, BORN_ICON_2X),
    "died": ("#d9cbb8", DIED_ICON, DIED_ICON_2X),
    "song": ("#f4c7d3", SONG_ICON, SONG_ICON_2X),
    "movie": ("#f1d49a", MOVIE_ICON, MOVIE_ICON_2X),
    "book": ("#d9e6c8", BOOK_ICON, BOOK_ICON_2X),
    "tv": ("#dccfee", TV_ICON, TV_ICON_2X),
}

BODY_COLOR = "#fff6ea"

CACHE_KEY = "two_day_trivia_pass"
CACHE_TTL = 60 * 60 * 24 * 90

def fonts():
    # (date bar, name line, description)
    if canvas.is2x():
        return "terminus-12", "terminus-16", "terminus-12"
    return "tom-thumb", "tb-8", "tom-thumb"

DATE_FONT, NAME_FONT, BODY_FONT = fonts()
DATE_BAR_HEIGHT = 14 if canvas.is2x() else 8
ICON_SIZE = 8 * SCALE

# Keep a long name looping for at least ~15 seconds, even when the
# description fits on screen and doesn't scroll.
MIN_FRAMES = 300 * SCALE

def fresh_number():
    # Used when the cache has nothing stored. The secure generator differs on
    # every render; the default one only changes every 15 seconds.
    return random.number(0, 1000000000, secure = True)

def shuffled(n, seed):
    # A Fisher-Yates shuffle of 0..n-1 driven by a small LCG, so the same seed
    # always gives the same order.
    order = list(range(n))
    state = seed
    for i in range(n - 1, 0, -1):
        state = (state * 1103515245 + 12345) % 2147483648
        j = (state // 65536) % (i + 1)
        order[i], order[j] = order[j], order[i]
    return order

def pass_order(key, n, p):
    # Every pass through a date's facts uses a new shuffle. If the new pass
    # would open with the fact that closed the previous one, swap it later.
    salt = 1 if key == "sep7" else 0
    order = shuffled(n, p * 2 + salt + 7)
    if p > 0 and n > 1 and order[0] == shuffled(n, (p - 1) * 2 + salt + 7)[n - 1]:
        order[0], order[1] = order[1], order[0]
    return order

def next_date(which):
    # Remember which date was shown last and flip to the other one, so the
    # display alternates even if a render is ever skipped.
    if which != "both":
        return which
    last = cache.get(CACHE_KEY + "_last")
    if last == "may21":
        key = "sep7"
    elif last == "sep7":
        key = "may21"
    else:
        key = "may21" if fresh_number() % 2 == 0 else "sep7"
    cache.set(CACHE_KEY + "_last", key, ttl_seconds = CACHE_TTL)
    return key

def next_index(key, n):
    # Each date keeps its own counter, so every one of its facts is shown
    # once per pass before any repeats. If the cache is empty (first run,
    # server restart), start at the beginning of a randomly chosen pass.
    counter_key = CACHE_KEY + "_" + key
    stored = cache.get(counter_key)
    if stored != None and stored.isdigit():
        k = int(stored)
    else:
        k = fresh_number() * n
    cache.set(counter_key, str(k + 1), ttl_seconds = CACHE_TTL)
    return k

def pick_fact(which):
    key = next_date(which)
    facts = DATES[key]["facts"]
    n = len(facts)
    k = next_index(key, n)
    return key, facts[pass_order(key, n, k // n)[k % n]]

def date_bar(date, year):
    return render.Box(
        width = WIDTH,
        height = DATE_BAR_HEIGHT,
        color = date["bg"],
        child = render.Padding(
            pad = (SCALE, 0, SCALE, 0),
            child = render.Row(
                expanded = True,
                main_align = "space_between",
                cross_align = "center",
                children = [
                    render.Text(date["label"], font = DATE_FONT, color = date["fg"]),
                    render.Text(str(year), font = DATE_FONT, color = date["fg"]),
                ],
            ),
        ),
    )

def name_line(kind, name, frames):
    # The icon stays put while a long name scrolls beside it. The name is
    # repeated so it keeps looping for as long as the description runs.
    color, icon, icon_2x = KINDS[kind]
    gap = 2 * SCALE
    width = WIDTH - ICON_SIZE - SCALE - gap
    text = render.Text(name, font = NAME_FONT, color = color)
    name_width = text.size()[0]
    if name_width <= width:
        scroller = text
    else:
        spacing = 16 * SCALE
        period = name_width + spacing
        reps = min(max(2, frames // period + 1), 40)
        children = []
        for i in range(reps):
            if i > 0:
                children.append(render.Box(width = spacing, height = 1))
            children.append(text)
        scroller = render.Marquee(width = width, delay = 20, child = render.Row(children = children))
    return render.Row(
        cross_align = "center",
        children = [
            render.Padding(
                pad = (SCALE, 0, gap, 0),
                child = render.Image(src = icon_2x if canvas.is2x() else icon, width = ICON_SIZE, height = ICON_SIZE),
            ),
            scroller,
        ],
    )

def description(text, height):
    if is_square():
        # Square panels have room to wrap the description and scroll it upward.
        return render.Marquee(
            height = height,
            scroll_direction = "vertical",
            offset_start = height,
            child = render.WrappedText(text, font = BODY_FONT, width = WIDTH - 2, align = "center", color = BODY_COLOR),
        )
    return render.Marquee(
        width = WIDTH,
        offset_start = WIDTH,
        child = render.Text(text, font = BODY_FONT, color = BODY_COLOR),
    )

def main(config):
    which = config.get("dates", "both")
    if which not in ("both", "may21", "sep7"):
        which = "both"

    key, fact = pick_fact(which)
    year, kind, name, text = fact

    name_height = ICON_SIZE + 2 * SCALE
    desc = description(text, HEIGHT - DATE_BAR_HEIGHT - name_height - 2)
    return render.Root(
        delay = 50 // SCALE,
        show_full_animation = True,
        child = render.Column(
            expanded = True,
            main_align = "space_between",
            children = [
                date_bar(DATES[key], year),
                render.Box(width = WIDTH, height = name_height, child = name_line(kind, name, max(desc.frame_count(), MIN_FRAMES))),
                desc,
            ],
        ),
    )

def get_schema():
    return schema.Schema(
        version = "1",
        fields = [
            schema.Dropdown(
                id = "dates",
                name = "Dates",
                desc = "Which date's trivia to show.",
                icon = "calendarDays",
                default = "both",
                options = [
                    schema.Option(display = "Alternate May 21 and September 7", value = "both"),
                    schema.Option(display = "May 21 only", value = "may21"),
                    schema.Option(display = "September 7 only", value = "sep7"),
                ],
            ),
        ],
    )
