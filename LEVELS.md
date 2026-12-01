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
| M / L | robotin summeri: soita säveliä 1–5 (aluksi vain 1–3) |
| Esc / P | tauko |
| F1–F6 | debug: törmäykset, tiedot, näkökenttä, teleporttihuone, uusi ja sama kenttä |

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

Uusi kenttä on yksi tiedosto `data/levels/<nimi>.lua`, ja teleporttihuoneeseen
sen saa lisäämällä rivin `tools/make_maps.py`:n `HUB_DESTINATIONS`-listaan.
Kenttä voi käyttää mitä tahansa generaattoria, Tiled-karttaa tai omaa
`build`-funktiota (generaattori `custom`). Lisäksi kentällä voi olla
`simulations`, `darkness`, `fov`, `spawns` (myös `on = { "grass" }` ja
`props`) ja `onLoad(level)` omille säännöille.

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

## Ideoita jatkoon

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
