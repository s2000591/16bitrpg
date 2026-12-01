# Kentät, olennot ja tehtävät

Projekti on hiekkalaatikkovaiheessa: kentät ovat kokeiluja ja
inspiraation hakua. Peli alkaa **teleporttihuoneesta** (`hub`), josta pääsee
kaikkiin kenttiin. Jokaisessa kentässä on aloituspisteen vieressä
paluuteleportti, ja F4 palauttaa huoneeseen mistä tahansa.

![Kierros kentissä](docs/levels/overview.png)

## Ohjaus

| Näppäin | Toiminto |
|---|---|
| WASD / nuolet | liike |
| Välilyönti / J | lyönti: rikkoo myös pensaat, sieniseinät, vahan ja homeen |
| E / K | käytä, puhu, lue |
| Q | vaihda työkalu (käsi, pora, naulapyssy, äänipulssi) |
| M | robotin summeri: soita säveliä 1–5 (aluksi vain 1–3) |
| V | robotin näkymä: 300 vuotta vanhat luokitukset, piilossa olevat olennot |
| Tab / L | havaintoloki |
| T | aikakiihdytin x8 |
| G | populaatiokäyrä |
| N | ekosysteemin musiikki päälle/pois |
| Esc / P | tauko |
| F1–F6 | debug: törmäykset, tiedot, näkökenttä, teleporttihuone, uusi ja sama kenttä |
| F8 | pyyhi tallennus |

## Kentät

| Kenttä | Generaattori | Mitä siellä on |
|---|---|---|
| **hub** | Tiled (`tools/make_maps.py`) | teleportit, opashologrammi, harjoituspääte ja -konsoli |
| **village** | `village` | kyläläiset ja heidän tehtävänsä, velho, rotat, kaiutin |
| **labyrinth_test** | `maze` + Tiled-kaivosasema | minotauri, kaivosaseman turvaopas (ohjauskoodit), malmisuoni, rakentajat |
| **living_labyrinth** | `life` (Maze-sääntö) + elävä simulaatio | seinät kasvavat ja sortuvat pelin aikana, rakentajat |
| **forest** | `forest` | liito-oravat (pähkinät kasvavat puiksi), käärmeet, lehmät |
| **chicken_farm** | `village` | kanojen vallankumous, kukko, aamulaulu |
| **hedge_maze** | `composite` (metsä + pyöreä labyrintti) | keskellä lehmä |
| **ruins** | `composite` (metsä + rauniot) | hologrammit, roskienkerääjä, velho, kaiutinosa |
| **pumping_station** | `custom` + rytmisimulaatio | männät iskevät tahdissa (96 bpm) |
| **crystal_cave** | `crystal`, pimeä | resonoivat kristallit (summerin päivitys), replikaattoripääte, hämähäkit |
| **slime_cave** | `physarum`, pimeä | limasieniverkosto, leviävä home, tulikärpäset |
| **ant_nest** | `ant_nest` + feromonit | muurahaispolut, robotti jättää hajujäljen |
| **hive** | `honeycomb` | mehiläiset puolustavat, kun vahaa rikotaan |
| **cheese_cave** | `cave` + leviävä home | juustoseinät, juustohiiret |
| **gene_bank** | `cave`, jää | liukas jää, lumi hidastaa, hylätyt prototyypit |
| **dark_mine** | `mine`, pimeä | hämähäkit, kaivosoppaat, rakentajat |
| **derelict_station** | `wfc` | roskienkerääjä, hologrammit |
| **puzzle_lab** | Tiled | viisi puzzlehuonetta (ks. alla) |
| **generator_zoo** | satunnainen | joka kerta eri generaattori (F5 = seuraava) |
| **desert** | `desert` | dyynimadot (älä liiku!), skarabeet malmipalloineen, malmisuonet, keidas-hologrammi, labyrintin suu |
| **ore_plant** | `custom` + sulatto | malmikouru → liukuhihna → sulatto → harkko → työpenkki; rakentajat ottavat tehtaan käyttöön, kuonaolennot, laava |
| **code_archaeology** | `codebase` | pelin oma lähdekoodi kerroksina, kommentit hologrammeina, pora kaivaa koodin läpi |
| **food_web** | `forest` + lisääntyminen | rotat, päästäiset, käärmeet, pöllöt; populaatiokäyrä, aikakiihdytin |
| **program_lab** | `custom` | ohjelmoitavat apurobotit ja ohjelmointipääte |
| **audio_canyon** | `audiomap` | kenttä on tehty biisistä, ja biisi soi taustalla |

Uusi kenttä on yksi tiedosto `data/levels/<nimi>.lua`, ja teleporttihuoneeseen
sen saa lisäämällä rivin `tools/make_maps.py`:n `HUB_DESTINATIONS`-listaan.
Kenttä voi käyttää mitä tahansa generaattoria, Tiled-karttaa tai omaa
`build`-funktiota (generaattori `custom`). Lisäksi kentällä voi olla
`simulations`, `darkness`, `fov`, `spawns` (myös `on = { "grass" }` ja
`props`) ja `onLoad(level)` omille säännöille.

## Malmi, harkot ja työkalut

Malmia saa monesta paikasta: houkuteltu minotauri kaivaa sitä malmisuonella,
kaivoksen ja aavikon malmisuonet (`ore_vein`) antavat malmia poralla, ja
skarabeiden malmipallot hajoavat malmiksi. Jalostamossa malmi pudotetaan
kouruun, liukuhihna vie sen sulattoon (kun virta on päällä) ja harkko tulee
ulos toiselle hihnalle. Työpenkillä harkoista tehdään työkaluja:

| Työkalu | Hinta | Mistä muuten | Mitä tekee |
|---|---|---|---|
| Manipulaattorikäsi | – | aina | lyö, rikkoo pensaat ja pehmeät seinät |
| Pora | 2 harkkoa | vanha kaivos, koodiarkeologia | kaivaa kaivettavat seinät, malmisuonista malmia |
| Naulapyssy | 3 harkkoa | rauniokaupunki | ampuu nauloja |
| Äänipulssi | 4 harkkoa | kristalliluola | tönäisee ja tainnuttaa biokoneet (ne ovat ääniohjattuja) |

## Erikoiset mekaniikat

- **Robotin näkymä (V):** maailma robotin vanhentuneiden rekisterien läpi.
  Kyläläiset ovat "SERVICE CLIENT 5743", lehmä "LIVESTOCK UNIT (CONTAINS
  FOREIGN CODE)" ja hiekan alla oleva dyynimato "SUBSURFACE CONTACT".
- **Havaintoloki (Tab):** olento etenee tilasta UNKNOWN tilaan CLASSIFIED
  ja lopulta tarkoituksen tunnistamiseen sen mukaan, kauanko sitä on katseltu.
- **Kieli on muuttunut:** {aaltosulkeissa} olevat sanat näkyvät sotkuna,
  kunnes robotti on kuullut ne kolmesti. Sen jälkeen robotti voi käyttää
  niitä itse (Ainon dialogissa "QUERY: BULLHEAD?").
- **Pysyvä maailma:** kentät muistavat tilansa, ja poissaoloaika simuloidaan
  palatessa. Tallennus tehdään automaattisesti (`save.json`).
- **Soiva ekosysteemi:** tapahtumat ovat rumpuja, olennot soittavat
  näkyessään. Omat samplet kansioon `data/music/samples/` (ks. README siellä).
- **Ravintoverkko:** `breeds` ja `hunger` komponentteina, populaatiot
  heilahtelevat. Kokeile ajaa aikaa x8 ja katsoa käyrää.
- **Ohjelmoitavat apurobotit:** kolme sääntöä "WHEN ehto → toiminto".
  Ehdot: ALWAYS, SEE RAT, SEE RUBBLE, SEE ORE, NEAR ME, FAR FROM ME, FACING
  SOFT WALL. Toiminnot: WAIT, FOLLOW, WANDER, CHASE RAT, REPAIR, DIG,
  COLLECT ORE, BRING ORE TO ME, FLEE.
- **Säännönvalitsin** elävässä labyrintissa: Maze, Mazectric, Coral, Anneal
  tai pysäytys.

## Tehtävät

| Tehtävä | Antaja | Kulku |
|---|---|---|
| **The bull head** | Old Aino (kylä) | löydä minotauri, opi ohjauskoodit kaivosaseman hologrammilta, houkuttele minotauri (3-2-1) malmisuonelle, raportoi |
| **The morning song** | Kukko (kanatila) | opi sävelet 4–5 (kristalliluola tai kaiutin), soita aamulaulu 1-3-5-3-1 kanojen lähellä |
| **The loudspeaker** | Veikko (kylä) | löydä kaiutinosa raunioista, korjaa kylän kaiutin (opettaa myös aamulaulun) |
| **Ratcatcher** | Liisa (kylä) | 5 rottaa mistä tahansa |
| **Squirrel business** | Eetu (kylä) | kerää 5 pähkinää metsästä ennen kuin niistä kasvaa puita |

Tehtävät ovat tiedostoja `data/quests/<id>.lua`, ja vaiheet tarkistetaan
lipuista. Dialogit ovat tiedostoja `data/dialogue/<id>.lua`. Robotti puhuu
työmaafraaseilla ("QUERY: LOCATION?", "ACKNOWLEDGED.", "WORK UNFINISHED.").

## Puzzlet

Puzzle-osat kytketään **kanavien** nimillä (`engine/signals.lua`). Tiledissä
ne annetaan objektin ominaisuuksina pistenimillä, esim.
`door.requires = "a,b"` tai `interact.level = "forest"`.

| Osa | Prefab | Toiminta |
|---|---|---|
| Painelaatta | `plate` | päällä, kun päällä on olento tai laatikko |
| Vipu | `lever` | E kääntää |
| Ovi | `door` | auki, kun `requires`-kanavat ovat päällä (`mode = "all"` tai `"any"`, `invert`) |
| Laatikko | `crate` | työnnettävä, painaa laattoja |
| Melodiakonsoli | `console` | soita koodi (`interact.code`) summerilla |
| Soluautomaattipääte | `terminal` | aseta alkusolut, ja sääntö kasvattaa kuvion maaliin (`data/puzzles/`) |
| Resonaattori | `resonator` | kristalli soi; kentän `onLoad` voi tarkkailla järjestystä |

**Puzzle-laboratoriossa** on viisi huonetta: laatikko laatalle, kaksi vipua
(AND), melodiakoodi, liitäjä (Life) ja kaksi laatikkoa + vipu, joka on jo
päällä. Teleporttihuoneessa ovat harjoitusversiot.

## Olennot

| Olento | Käytös | Tarinassa |
|---|---|---|
| rotta | vaeltaa, pakenee uhkaa | ei kenenkään ohjelma, alkuperäinen ongelma |
| päästäinen | kaivaa, kun häiritään | tuotiin syömään rottia, alkoi kaivaa |
| minotauri | partio → valmistautuminen → ryntäys → seinä murtuu → tainnoksissa; ääniohjaus 1-1-2 (pysähdy), 3-2-1 (seuraa); jää kaivamaan malmisuonelle | elävä tunnelinporaaja, labyrintti on sen sivutuote |
| rakentaja | korjaa soran seinäksi | uusin bioratkaisu päästäisiä vastaan, rytmi hukassa |
| velho | zappaa rotat suorassa linjassa, huutaa loitsuja (dungeonin sprite) | tuholaistorjuntarobotti, persoonana arkiston fantasiahahmo |
| käärme | luikertelee, jahtaa päästäisiä ja rottia, puree | tuotiin syömään päästäisiä |
| liito-orava | juoksee, liitää seinien yli, pudottaa pähkinöitä, joista kasvaa puita (dungeonin sprite) | metsitysohjelma |
| kana | parveilee; kapinassa seuraa ja nokkii; aamulaulu rauhoittaa | ruoantuotanto, menetti rytminsä |
| lehmä | laiduntaa, tuijottaa robottia, rynnii, ei kestä seinää | sisältää minotaurin ohjelmanpätkiä |
| hämähäkki | ampuu hidastavaa verkkoa | silkkiä kaapeleihin |
| muurahainen | feromonipolut ruoan ja pesän välillä | järjestelmän tietokone |
| mehiläinen | lentelee kotinsa lähellä, hyökkää vahan rikkojan kimppuun | pölytysohjelma |
| hologrammi | toistaa vanhoja ohjeita, voi jutella | opastus- ja varoitushologrammit |
| roskienkerääjä | siivoaa soran; kerää robotin, joka seisoo paikallaan (vie teleporttihuoneeseen) | kerää asiat, joihin kukaan ei viittaa |
| tulikärpänen | valaisee pimeää | bioluminesenssi |
| kyläläinen, kukko | kävelevät kotinsa lähellä, juttelevat | maaseudun koalitio |
| prototyypit (H-6, C-12) | jänis kuudella jalalla, kana liian monella | hylättyjen prototyyppien holvi |
| dyynimato | hiekan alla, seuraa tärinää (liikettä), nousee puremaan | kastelujärjestelmän poraaja ilman valvontaa |
| skarabee | kerää malmipölyä palloiksi ja vierittää niitä | biologinen malminkerääjä |
| kaikulepakko | lentää pimeässä, kaikuluotaus valaisee hetkeksi | biologinen kartoitusdrooni |
| kuonaolento | kuuma, hidas, jättää kuumaa kuonaa, kuollessa malmia | sulaton jäte, joka liikkuu |
| pöllö | lentää, sukeltaa rottien ja käärmeiden päälle, lisääntyy | ravintoverkon huippu |
| apurobotti | ajaa sille kirjoitettua ohjelmaa | samaa sarjaa kuin robotti, pienempi |
| tehtaan käyttäjä | rakentaja, joka kuittaa vuoron 287 vuoden tauon jälkeen | vuoro 4471 |

## Otusideoita (ei vielä toteutettu)

Sama kaava kuin nykyisillä: fantasiahahmo, scifi-selitys ja yksi yksinkertainen sääntö.

**Arkiston peliosastolta** (järjestelmä ei erottanut pelejä biologiasta):

| Otus | Sääntö ja käyttö | Tarinassa |
|---|---|---|
| **Ratsu** | liikkuu vain L-hypyin ja hyppää seinien yli; selässä pääsee muuten saavuttamattomiin paikkoihin | kuriirieläin, jonka liiketaulukko tuli shakkitiedostosta |
| **Matopelin käärme** | kasvaa jokaisesta syödystä päästäisestä, ei voi ylittää omaa häntäänsä; pitkä käärme tukkii käytävät, ja sen voi johdattaa umpisolmuun | tuholaistorjunta, jonka säännöt tulivat matopelistä |
| **Miinakukka** | terälehtien määrä = haudattujen asioiden määrä ympärillä; aavikolla näyttää dyynimadot ennalta | vanha maaperäanturi |

**Laskennan eläimet** (järjestelmä siirsi laskentansa biologiaan; roskienkerääjän sukua):

| Otus | Sääntö ja käyttö | Tarinassa |
|---|---|---|
| **Jonottajat** | asettuvat jonoon kaiken eteen, mikä näyttää tiskiltä; tukkivat ovia, jonon voi siirtää pystyttämällä "tiskin" muualle | FIFO-jono; virkailijarobotti arvostaa |
| **Lukkiutujat** | kaksi kohteliasta otusta kapeassa käytävässä, kumpikin odottaa toisen menevän ensin | deadlock, kestänyt 40 vuotta |
| **Osoitinlintu** | osoittaa aina yhtä asiaa; jos kohdetta ei enää ole, roskienkerääjä hakee linnun. Opetettuna osoittamaan robottia suojaa robotin roskienkerääjältä | osoitin / roikkuva osoitin |

**Myyttiosastolta:**

| Otus | Sääntö ja käyttö | Tarinassa |
|---|---|---|
| **Peikko sillalla** | kysyy arvoituksen eikä päästä ohi; kyläläiset kiertävät, robotti osaa vastata protokollalla | tunnistautumiskysely, jonka vastauksia kukaan ei muista |
| **Lohikäärme** | makaa metallikasan päällä, "tulenhenkäys" on kaasun soihdutus; jos sen häätää, kaasua kertyy kaivokseen | kierrätyslaitoksen sulatto-organismi, kerää romua |
| **Tonttu** | siivoaa öisin, suuttuu jos nähdään; kyläläiset jättävät puuroa (ravinnetahnaa) tietämättä miksi. Jos robotti tekee sen työt, se alkaa "korjata" vääriä asioita | kotitalouden huoltoyksikkö |
| **Halla** | jäädyttää maan allaan, hakeutuu lämmön luo ja seuraa robottia; pelottava mutta vaaraton | kylmäorganismi, joka piti geenipankin kylmänä: pankki sulaa, koska Halla lähti vaeltamaan |
| **Näkki** | laulaa kaivossa; laulu on dyynimatojen kotiinkutsusignaali eli ohjauskoodi madolle | vedenoton majakka |

**Omia:**

| Otus | Sääntö ja käyttö | Tarinassa |
|---|---|---|
| **Matkija** | toistaa robotin summerisävelet viiveellä ja kantaa ne muualle: kaukosäädin, joka soittaa 3-2-1:n väärällä hetkellä. Vanhimmat osaavat pätkän hymnistä | lintu, viestinviejä |
| **Varaajat** | lauma hakeutuu sähkön luo (ja robotin kimppuun); johdatettuna kaiuttimelle antaa sille virran | sähköverkon akkueläimet |
| **Ratikkatoukka** | jättitoukka kulkee kiskoferomonia pitkin lyhyttä pätkää edestakaisin; kaupunkilaiset matkustavat sillä | kaupungin "toimiva raitiovaunu" |
| **Kirjatoukat** | syövät tekstiä; söivät biologian ja sadut samaan mahaan | arkiston indeksoijat: fantasiaolentojen alkusyy, tarinan käännekohta |

## Muita ideoita (1.12.2026)

- **Sääntökortti havaintolokiin:** kun olento on ymmärretty, loki näyttää sen tilakoneen kaaviona
  (käytökset ovat jo dataa, joten kaavio piirtyy niistä).
- **Kuuntelutila:** olennon tilat soivat sävelinä, jolloin säännön voi oppia korvalla ennen kuin loki tunnistaa sen.
- **Hymni palasina:** jokaisessa kentässä jokin olento muistaa yhden fraasin (Matkija, kristallit, kaupungin
  kaiuttimet). Pelaaja kokoaa uuden melodian itse, ja siitä tulee ekosysteemin kello.
- **Eri kellot:** melodian loputtua alueet ovat ajautuneet omiin rytmeihinsä (pumppuasema, kukko, vuorovesi).
  Kahden rytmin rajalla olennot törmäilevät: puzzle.
- **Laskeutumisaluksen liturgia:** kyläläisten temppelimessu on aluksen käynnistystarkistuslista ulkoa
  opeteltuna. Robotti tunnistaa sen ja voi "vastata" oikeassa kohdassa.
- **Väärä luokitus:** robotti arkistoi uuden olennon johonkin 300 vuotta vanhaan kategoriaan, ja valinta
  määrää, miten apurobotit kohtelevat sitä.

## Ideoita jatkoon (seuraava kierros)

- **Biisin soittopaikka kanjonissa:** robotin x-sijainti = biisin aika, eli
  kävely "scrubbaa" biisiä.
- **Kielen oppiminen kirjoista:** arkistosta sanakirjoja, ja robotti
  käyttää sanoja väärin ("QUERY: IS THIS YOUR BULLHEAD?").
- **Apurobottiparvi** ja ehtoihin muisti (laskurit), jolloin säännöistä
  tulee pieni ohjelmointikieli.
- **Toistuvat teemat** (ks. STORY.md "Recurring themes"): ratkaisu tuottaa
  uusia ongelmia, pelottava olento onkin hyödyllinen, robotin saapuminen
  järkyttää tasapainoa.
- **Seuraukset-sivu havaintolokiin:** robotti kirjaa syy-seuraussuhteet sitä
  mukaa kuin ne paljastuvat (myös viiveellä, kun palataan kenttään).
- **Rosvojoukko:** vallankumouksen karkottamat kyläläiset ilmestyvät toiseen
  kenttään rosvoina; vallankumouseläimet jäävät rauhoittamisen jälkeen
  "sekopäisiksi" (oma käytöstila).
- **Robotti elävänä soluna** elävässä labyrintissa, **hälytysferomoni**
  muurahaispesässä robotin askelista, **valo herättää lepakot** pimeässä
  kaivoksessa, **ovi rikkoo kylmän** geenipankissa.
- **Hiljainen saapuminen:** loppupään kentissä robotti ei enää häiritse (tarinallinen, ei mekaniikka).
- **Ekosysteemimusiikin tallennus:** pelin soittama "biisi" tallennetaan
  MIDI-tiedostoksi, jonka voi avata FL Studiossa.

## Vanhempia ideoita

- **Kaapelikanava:** pieni, ahdas kenttä seinien sisällä, jossa seurataan
  kaapelia päästäisten katkaisukohtaan. Tarinan avainhetki.
- **Robottivarikko** tukikohdaksi: korjaukset, päivitykset ja havaintolokin
  selaus. Teleporttihuone voisi muuttua siksi.
- **Havaintoloki omana näkymänään:** olennot "unknown" → tunnistettu →
  tarkoitus selvitetty.
- **Elävä labyrintti + minotauri:** minotaurin ryntäys ja Maze-sääntö
  samassa kentässä. Rakentajat korjaavat, minotauri rikkoo ja sääntö kasvattaa.
- **Kanojen goa-kenttä:** kapinan rytmi rytmisimulaatiolla, kaakatus iskulla.
- **Ääni-ekosysteemi:** useampi olento reagoi melodioihin (mehiläiset
  rauhoittuvat, kristallit resonoivat toisiinsa ketjuna).
- **Dynaamiset generaattorit:** kristallit kasvavat pelin aikana (DLA
  simulaationa), ja limasieni hakeutuu robotin pudottamaan ruokaan.
