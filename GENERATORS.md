# Karttageneraattorit

Tämä tiedosto on generoitu: `love . --docs` kirjoittaa sen generaattoreiden
omista tiedoista. Jokaisen generaattorin kuvaus tulee sen tiedoston alun
kommentista, ja säätötaulukko tulee `params`-listasta. Yleisosa on tiedostossa
`docs/generators_intro.md`. Esikatselukuvat tehdään komennolla
`love . --preview` (yhdelle generaattorille esim. `love . --preview cave`).

Esikatselukuvissa kiinteät ruudut (seinät, puut, vesi) on tummennettu, jotta
rakenne erottuu pienessäkin kuvassa.

![Yksi esimerkki jokaisesta generaattorista](docs/generators/overview.png)

## Käyttö kentässä

Generaattori valitaan kenttämäärittelyssä (`data/levels/*.lua`), ja kaikkia
säätöjä voi muuttaa samassa paikassa:

```lua
map = {
    generator = "cave",
    width = 80, height = 50,
    fill = 0.5, iterations = 6,          -- generaattorin omat säädöt
    stamps = { { tiled = "data/maps/center_room.tmj", at = "center" } },
},
```

Kaikille generaattoreille yhteiset asetukset:

| Asetus | Merkitys |
|---|---|
| `generator` | Generaattorin nimi (alla) |
| `width`, `height` | Koko ruutuina. Oletus tulee generaattorilta |
| `stamps` | Tiled-palat, jotka leimataan karttaan. Generaattori jättää niiden alueen rauhaan. `at = "center"`, `"random"` tai `{x, y}` |
| `background` | Ruutu, jolla kartta täytetään ennen generointia (oletus: generaattorin `wall`) |
| `connect` | `false` ottaa yhdistämisen pois. Oletuksena kaikki erilliset alueet yhdistetään kaivamalla |
| `carve` | Ruutu, jolla yhdistävät käytävät kaivetaan (oletus: generaattorin `floor`) |
| `carveOver` | Mitä kaivetaan tiettyjen ruutujen kohdalle, esim. `{ water = "bridge" }` |
| `floorVariants` | Koristeet `floor`-ruutujen sekaan, esim. `{ moss = 0.05 }` |
| `seed` (kentässä) | Sama siemen tuottaa aina saman kartan |

Kaikki kartat ovat yhtenäisiä: jokaiseen lattiaruutuun pääsee. Testit
tarkistavat tämän jokaiselle esimerkille kolmella siemenellä.

## Oma generaattori

Uusi generaattori on yksi tiedosto `engine/generators/<nimi>.lua`, ja se
löytyy automaattisesti:

```lua
local Grid = require("engine.grid")

return {
    description = "Lyhyt kuvaus",
    params = {
        { "density", 0.5, "selitys säädölle" },
        { "wall", "wall", "seinäruutu" },
        { "floor", "floor", "lattiaruutu" },
    },
    presets = { { name = "default" }, { name = "dense", density = 0.8 } },
    generate = function(map, opts, rng, reserved)
        local g = Grid.new(map.width, map.height, true)
        -- ... työtä ruudukolla ...
        g:paint(map, reserved, function(wall) return wall and opts.wall or opts.floor end)
        -- voi palauttaa olentoja: return { { type = "rat", x = px, y = py } }
    end,
}
```

`engine/grid.lua` sisältää työkalut, joista generaattorit on rakennettu:

| Työkalu | Mitä tekee |
|---|---|
| `Grid:automatonStep("B678/S345678")` | Yksi soluautomaatin askel millä tahansa Life-säännöllä |
| `Grid:regions(ehto)` | Yhtenäiset alueet, suurin ensin |
| `Grid:removeSmall`, `Grid:keepLargest` | Pienten alueiden siivous |
| `Grid:distanceField(ehto)` | Etäisyys lähimpään ruutuun (esim. seinään) |
| `Grid.noise(w, h, rng, scale, octaves)` | Fraktaalikohina 0..1 |
| `Grid.poisson(w, h, r, rng, ehto)` | Tasaisesti hajautetut pisteet |
| `Grid.cheapestPath(...)` | Painotettu reitinhaku (mutkittelevat polut ja tunnelit) |
| `Grid.line`, `Grid:ellipse`, `Grid:brushLine`, `Grid:rect` | Piirtäminen |

## Toteutetut ideat ja jatko

Kenttäsimulaatioina (ks. ENGINE.md) on jo toteutettu elävä labyrintti
(Maze-sääntö pyörii pelin aikana), rytmikenttä (männät tahdissa), muurahaisten
feromonit ja leviävä home. Generaattoreina on toteutettu WFC, yhdistelmä ja
kylä.

Jatkoideoita:
- DLA-kristallit ja limasieni simulaatioina, jotka kasvavat pelin aikana
- WFC:n esimerkit suoraan Tiled-kartoista
- Generaattorit, jotka palauttavat olentoja ja puzzle-osia (kuten kylä ja
  muurahaispesä jo tekevät)


## Sisällys

- [ant_nest](#ant_nest): Muurahaispesä poikkileikkauksena: kuilut, litteät kammiot, kuningattaren kammio
- [audiomap](#audiomap): Musiikista kartta: äänitiedoston voimakkuus, basso, iskut ja diskantti kanjoniksi
- [burrows](#burrows): Satunnaiskävelijät kaivavat tunneleita (päästäiset, juoppo kävelijä)
- [cave](#cave): Orgaaniset luolat soluautomaatilla (Life-tyyppinen sääntö)
- [circular](#circular): Pyöreä labyrintti renkaineen ja keskussaleineen
- [codebase](#codebase): Koodiarkeologia: pelin oma lähdekoodi kerroksina, kommentit hologrammeina
- [composite](#composite): Yhdistelmä: useampi generaattori samaan karttaan omiin alueisiinsa
- [crystal](#crystal): Kristalliluola: luolan seinistä kasvaa haarautuvia kristalleja (DLA)
- [custom](#custom): Kenttäkohtainen build-funktio kentän määrittelyssä
- [desert](#desert): Aavikko: dyynit, hiekkakivimesat malmisuonineen, joenuoma, suola, keidas, labyrintin suu
- [dungeon](#dungeon): Huoneet + labyrintti + ovet (Rooms and Mazes), umpikujat karsittu
- [forest](#forest): Metsä: puut kohinan ja Poisson-levityksen mukaan, aukiot, joki ja polut
- [honeycomb](#honeycomb): Mehiläiskenno: kuusikulmiokennot, labyrintti kennojen läpi, hunajakennot
- [life](#life): Mikä tahansa Life-tyyppinen soluautomaattisääntö (Maze, Coral, Day & Night...)
- [maze](#maze): Labyrintit seitsemällä algoritmilla, säädettävä käytävän leveys ja silmukat
- [mine](#mine): Kaivos: kiskotasot, pystykuilut, sivuperät, malmitaskut ja sortumat
- [none](#none): Ei generointia: pelkkä täyttö ja Tiled-palat
- [physarum](#physarum): Limasieniverkosto (Physarum-agenttisimulaatio), ruoanlähteet kammioina
- [rooms](#rooms): Huoneet ja käytävät (rotLove: Digger, Uniform, Rogue, Brogue)
- [ruins](#ruins): Rauniokaupunki: BSP-korttelit, rakennukset, rappeutuminen ja kasvillisuus
- [turmite](#turmite): Turmiitit (Langtonin muurahainen): minotaurin kaivusääntö
- [village](#village): Kylä: aukio, kaivo, talot, pellot, kanatarha, polut ja metsäreuna; asukkaat
- [voronoi](#voronoi): Voronoi-solut huoneina, Lloyd-relaksaatio, erikoissolut (vesi, kuilu, sammal)
- [wfc](#wfc): Wave Function Collapse: oppii rakenteen käsin piirretystä esimerkistä

## ant_nest

```
Muurahaispesä poikkileikkauksena: pinta ylhäällä, kammiot syvyydessä.

Oikeiden muurahaispesien valukset (kuuluisat alumiinivalut) näyttävät
tältä: pystysuoria kuiluja ja niiden varrella litteitä, vaakasuoria
kammioita. Kammiot sijoitetaan Poisson-levityksellä, kukin yhdistetään
lähimpään yläpuolella olevaan kammioon mutkittelevalla tunnelilla
(painotettu reitinhaku), ja pinnalle on suuaukot.

Erikoiskammiot: syvimmällä kuningattaren kammio, sienitarhat ja
ruokavarastot. Tarinassa muurahaispesä on järjestelmän tietokone.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `surface` | `5` | pinnan korkeus ruutuina |
| `chamberSpacing` | `9` | kammioiden välimatka |
| `chamberWidth` | `4` | kammion puolileveys |
| `chamberHeight` | `1.6` | kammion puolikorkeus |
| `entrances` | `3` | suuaukkoja pinnalle |
| `extraTunnels` | `0.25` | ylimääräisten tunneleiden osuus (silmukat) |
| `gardens` | `0.25` | sienitarhakammioiden osuus |
| `stores` | `0.15` | ruokavarastojen osuus |
| `ants` | `0` | muurahaisia pesän suulle (olentoina) |
| `wall` | `"earth_wall"` | maa |
| `floor` | `"earth_floor"` | tunneli |
| `surfaceTile` | `"grass"` | pinta |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview ant_nest`):

*colony*  
![ant_nest/colony](docs/generators/ant_nest__colony.png)

*deep*: `chamberSpacing = 7, chamberWidth = 3, entrances = 2, extraTunnels = 0.4`  
![ant_nest/deep](docs/generators/ant_nest__deep.png)

*sprawling*: `chamberHeight = 2.2, chamberSpacing = 12, chamberWidth = 6`  
![ant_nest/sprawling](docs/generators/ant_nest__sprawling.png)


## audiomap

```
Musiikista kartta: äänitiedosto analysoidaan, ja kanjoni seuraa biisiä
vasemmalta oikealle (x-akseli = aika).

  * kokonaisvoimakkuus (RMS)   -> kanjonin leveys: hiljainen kohta on kapea
                                  sola, drop leveä halli
  * basso (alipäästö)          -> kanjonin korkeusasema ja joki pohjalla
  * iskut (voimakkuuden nousu) -> pilarit ja kivet kanjonissa
  * diskantti (ylipäästö)      -> kristalleja seinämiin
  * breakdown (ei bassoa)      -> avoin aukio, sammalta

Kokeile omalla biisillä: file = "data/music/oma.ogg". Demo on
tools/make_demo_track.py:n tekemä goa-pätkä.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `file` | `"data/music/demo_goa.wav"` | äänitiedosto (wav/ogg/mp3) |
| `widthScale` | `1` | kanjonin leveyden kerroin |
| `pillars` | `0.6` | iskujen herkkyys pilareille (0 = ei pilareita) |
| `river` | `true` | basso tekee joen pohjalle |
| `wall` | `"rock"` | kanjonin seinät |
| `floor` | `"floor"` | kanjonin pohja |
| `width` | `160` | leveys (aikaa vasemmalta oikealle) |
| `height` | `48` | korkeus |

**Esimerkit** (`love . --preview audiomap`):

*demo_goa*  
![audiomap/demo_goa](docs/generators/audiomap__demo_goa.png)

*lava_canyon*: `floor = "cracked_earth", pillars = 1, wall = "sandstone"`  
![audiomap/lava_canyon](docs/generators/audiomap__lava_canyon.png)


## burrows

```
Päästäisten tunnelit: satunnaiskävelijät kaivavat maata.

Jokainen kaivaja jatkaa samaan suuntaan, kääntyy välillä (turn) ja
voi haarautua uudeksi kaivajaksi (branch). Välillä se kaivaa pesäkammion
(chamber). Kaivaminen loppuu, kun haluttu osuus kartasta on kaivettu.
turn = 1 ja branch = 0 on klassinen "juoppo kävelijä", josta tulee
möhkälemäisiä luolia.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `diggers` | `3` | aloittavien kaivajien määrä |
| `coverage` | `0.3` | kaivetaan kunnes tämä osuus kartasta on lattiaa |
| `turn` | `0.12` | kääntymisen todennäköisyys askeleella |
| `branch` | `0.01` | haarautumisen todennäköisyys askeleella |
| `chamber` | `0.004` | pesäkammion todennäköisyys askeleella |
| `chamberSize` | `2.5` | pesäkammion säde |
| `radius` | `0` | tunnelin säde (0 = yhden ruudun tunneli) |
| `maxDiggers` | `40` | kaivajien enimmäismäärä |
| `wall` | `"earth_wall"` | seinäruutu |
| `floor` | `"earth_floor"` | lattiaruutu |
| `chamberFloor` | `"moss"` | pesäkammion lattia |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview burrows`):

*shrew_tunnels*  
![burrows/shrew_tunnels](docs/generators/burrows__shrew_tunnels.png)

*drunkard*: `branch = 0, chamber = 0, coverage = 0.4, diggers = 1, floor = "floor", turn = 1, wall = "rock"`  
![burrows/drunkard](docs/generators/burrows__drunkard.png)

*nests*: `branch = 0.005, chamber = 0.02, chamberSize = 3.5, coverage = 0.35, diggers = 2, turn = 0.2`  
![burrows/nests](docs/generators/burrows__nests.png)

*wide_tunnels*: `branch = 0.006, coverage = 0.4, radius = 1, turn = 0.05`  
![burrows/wide_tunnels](docs/generators/burrows__wide_tunnels.png)


## cave

```
Luolat soluautomaatilla.

Kartta täytetään satunnaisesti seinällä (fill), ja sääntöä ajetaan
muutaman kierroksen. Klassinen sääntö B5678/S45678: tyhjästä tulee seinä,
jos ympärillä on vähintään 5 seinää, ja seinä säilyy, jos ympärillä on
vähintään 4. Satunnainen kohina siloittuu orgaanisiksi luoliksi.

openFix (Jim Babcockin kikka): ensimmäisillä kierroksilla myös ruutu, jonka
kahden ruudun säteellä on hyvin vähän seinää, muuttuu seinäksi. Isot
avoimet alueet saavat näin pilareita.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `fill` | `0.47` | alkutäytön seinäosuus (0..1) |
| `rule` | `"B5678/S45678"` | soluautomaatin sääntö, elävä = seinä |
| `iterations` | `5` | säännön kierrokset |
| `openFix` | `0` | montako ensimmäistä kierrosta käyttää pilarisääntöä (0 = ei) |
| `smooth` | `1` | lopuksi pehmennyskierroksia säännöllä B5678/S5678 |
| `minWallSize` | `8` | pienemmät seinäsaarekkeet poistetaan |
| `minFloorSize` | `20` | pienemmät taskut täytetään (muut yhdistetään) |
| `wall` | `"wall"` | seinäruutu |
| `floor` | `"floor"` | lattiaruutu |
| `floorVariants` | `{ moss = 0.03, rubble = 0.02 }` | koristeruudut todennäköisyyksineen |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview cave`):

*classic*  
![cave/classic](docs/generators/cave__classic.png)

*open*: `fill = 0.42, iterations = 4`  
![cave/open](docs/generators/cave__open.png)

*twisty*: `fill = 0.5, iterations = 6, rule = "B678/S345678", smooth = 0`  
![cave/twisty](docs/generators/cave__twisty.png)

*pillars*: `fill = 0.45, iterations = 7, openFix = 4`  
![cave/pillars](docs/generators/cave__pillars.png)

*dense*: `fill = 0.53, iterations = 5, smooth = 2`  
![cave/dense](docs/generators/cave__dense.png)


## circular

```
Pyöreä labyrintti (theta maze): renkaita keskuksen ympärillä, ja
ulommissa renkaissa enemmän soluja. Keskellä on avoin sali (minotaurin
pesä?). Labyrintti on virittävä puu (syvyyshaku), joten keskelle on
tasan yksi reitti, ellei braid-asetus lisää silmukoita.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `rings` | `9` | renkaiden määrä (kartan koko rajoittaa) |
| `corridor` | `2` | käytävän leveys ruutuina |
| `centerRadius` | `3.5` | keskussalin säde ruutuina |
| `cellArc` | `6` | tavoiteltu solun kaaren pituus ruutuina (pienempi = enemmän soluja) |
| `braid` | `0.1` | lisäaukkojen osuus |
| `wallThickness` | `1.5` | seinän paksuus (alle 1.4 vuotaa vinoissa kohdissa) |
| `wall` | `"wall"` | seinäruutu |
| `floor` | `"floor"` | lattiaruutu |
| `centerFloor` | `"metal_floor"` | keskussalin lattia |
| `width` | `61` | leveys |
| `height` | `61` | korkeus |

**Esimerkit** (`love . --preview circular`):

*classic*  
![circular/classic](docs/generators/circular__classic.png)

*tight*: `braid = 0, cellArc = 4, corridor = 1, rings = 14`  
![circular/tight](docs/generators/circular__tight.png)

*wide_open*: `braid = 0.35, cellArc = 8, corridor = 3, rings = 6`  
![circular/wide_open](docs/generators/circular__wide_open.png)


## codebase

```
Koodiarkeologia: kenttä kaivetaan pelin omasta lähdekoodista.

Tarinan ohjelmoija-arkeologit kaivavat 800 vuoden kerrostunutta koodia.
Tässä kentässä kerrokset ovat tämän pelin tiedostoja: ylimpänä uusin
(pelin säännöt, kentät), syvemmällä moottori ja pohjalla kirjastot, joita
kukaan ei enää ymmärrä. Jokainen merkki on seinää, välilyönnit ja tyhjät
rivit ovat käytäviä. Kommentit (suomeksi!) ovat hologrammien repliikkejä.

Seinissä näkyy itse koodi (kentän drawOverlay piirtää merkit). Koodiseinät
ovat kaivettavia, joten poralla voi kaivaa lähdekoodin läpi.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `strata` | `{ data/levels, game, states, behaviours, engine/simulations, engine/generators, engine, lib }` | kerrokset ylhäältä alas (kansiot) |
| `linesPerFile` | `14` | montako riviä kustakin tiedostosta |
| `filesPerStratum` | `3` | montako tiedostoa kerrosta kohden |
| `tunnels` | `3` | eroosiotunneleita (madot kaivavat koodin läpi) |
| `holograms` | `10` | kommenttihologrammeja |
| `wall` | `"code_wall"` | koodiseinä |
| `floor` | `"code_floor"` | käytävä |
| `width` | `96` | leveys (merkkejä) |
| `height` | `110` | korkeus (rivejä) |

**Esimerkit** (`love . --preview codebase`):

*this_game*  
![codebase/this_game](docs/generators/codebase__this_game.png)


## composite

```
Yhdistelmä: kartta koostetaan useammasta generaattorista. Jokainen osa
generoidaan omaan suorakulmioonsa, ja myöhempi osa piirtyy aiemman päälle.
Lopuksi kaikki yhdistetään (kuten muissakin generaattoreissa).

  map = { generator = "composite", width = 80, height = 50, parts = {
      { generator = "forest" },                              -- koko kartta
      { generator = "ruins", rect = { 20, 12, 40, 26 } },    -- keskelle
  } }
rect = { x, y, w, h } ruutuina; ilman rectiä osa täyttää koko kartan.
Osan muut kentät ovat sen generaattorin säätöjä.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `parts` | `{  }` | osat: { generator = ..., rect = {x, y, w, h}, ...säädöt } |
| `wall` | `"wall"` | täyte |
| `floor` | `"floor"` | yhdistämisen ruutu |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview composite`):

*forest_ruins*: `floor = "path", parts = { table: 0x7f08d605d6b0, table: 0x7f08d605d730 }, wall = "tree"`  
![composite/forest_ruins](docs/generators/composite__forest_ruins.png)

*cave_and_mine*: `parts = { table: 0x7f08d605d960, table: 0x7f08d605da80 }, wall = "rock"`  
![composite/cave_and_mine](docs/generators/composite__cave_and_mine.png)

*maze_in_forest*: `floor = "path", parts = { table: 0x7f08d68a1ed0, table: 0x7f08d68a1f18 }, wall = "tree"`  
![composite/maze_in_forest](docs/generators/composite__maze_in_forest.png)

*hive_in_cave*: `parts = { table: 0x7f08d68a21a8, table: 0x7f08d68a2258 }, wall = "rock"`  
![composite/hive_in_cave](docs/generators/composite__hive_in_cave.png)


## crystal

```
Kristalliluola: soluautomaattiluolan seiniin kasvaa kristalleja
diffuusiorajoitteisella kasautumisella (DLA).

DLA: hiukkaset vaeltavat satunnaisesti, kunnes osuvat kristalliin, ja
tarttuvat siihen. Kärjet ottavat vastaan eniten hiukkasia, joten syntyy
haarautuvia, lumihiutalemaisia muotoja kuten oikeissa mineraaleissa
(dendriitit). Kristallit ovat läpinäkyviä mutta kiinteitä: niiden läpi
näkee muttei kulje.

Tarinassa mineraaleja keräävät eliöt kasvattavat resonoivia kristalleja.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `fill` | `0.43` | luolan alkutäyttö |
| `iterations` | `5` | luolan soluautomaattikierrokset |
| `rule` | `"B5678/S45678"` | luolan sääntö |
| `seeds` | `10` | kristallien siemenet seinissä |
| `particles` | `450` | hiukkasten määrä (kristallin koko) |
| `stickiness` | `0.5` | tarttumisen todennäköisyys |
| `branching` | `0.15` | todennäköisyys tarttua myös vinosti (isompi = tuuheampi) |
| `launchRadius` | `10` | hiukkaset lähtevät tämän säteen päästä kristallista |
| `glowChance` | `0.2` | todennäköisyys hehkulattialle kristallin vieressä |
| `wall` | `"rock"` | luolan seinä |
| `floor` | `"floor"` | lattia |
| `crystal` | `"crystal"` | kristalli |
| `glow` | `"ice"` | kristallien ympärillä oleva lattia |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview crystal`):

*geode*  
![crystal/geode](docs/generators/crystal__geode.png)

*dendrites*: `branching = 0.05, particles = 700, seeds = 6, stickiness = 0.3`  
![crystal/dendrites](docs/generators/crystal__dendrites.png)

*crystal_forest*: `branching = 0.3, fill = 0.4, particles = 1000, seeds = 28`  
![crystal/crystal_forest](docs/generators/crystal__crystal_forest.png)


## custom

```
Kenttäkohtainen rakennusfunktio: kentän määrittely antaa build-funktion,
joka tekee kartan itse (usein muiden generaattoreiden ja Gridin avulla).
  map = { generator = "custom", width = 60, height = 30,
          build = function(map, opts, rng, reserved) ... return objects end }
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `build` | `nil` | function(map, opts, rng, reserved) -> objektit |
| `wall` | `"wall"` | täyte |
| `floor` | `"floor"` | yhdistämisen ruutu |
| `width` | `60` | leveys |
| `height` | `40` | korkeus |


## desert

```
Aavikko: dyynit, hiekkakivimesat malmisuonineen, kuivunut joenuoma,
suolatasangot ja keidas. Reunalla labyrintin suu (STORY.md: "A labyrinth
mouth at the edge of the desert is known, but nobody goes in").

  * dyynit: kohinan ääriviivat (dune_ridge) tuulen suuntaan venytettyinä
  * mesat: korkein kohina -> hiekkakivi, jonka sisällä malmisuonia
  * joenuoma: mutkitteleva halkeillut maa (cracked_earth)
  * suola: matalin kohina kuivuneiden järvien pohjilla
  * keidas: vettä, ruohoa ja puita (tai kangastus)
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `scale` | `14` | maaston mittakaava |
| `mesas` | `0.78` | kohinan raja, jonka yläpuolella on hiekkakiveä (pienempi = enemmän) |
| `ore` | `0.12` | malmisuonien osuus mesojen reunoilla |
| `salt` | `0.18` | kohinan raja, jonka alapuolella on suolaa |
| `wind` | `1.6` | tuulen venytys (dyynit pitkittyvät vaakasuunnassa) |
| `riverbed` | `true` | kuivunut joenuoma |
| `oasis` | `true` | keidas |
| `labyrinthMouth` | `true` | labyrintin suu reunalla (teleportti labyrinttiin) |
| `wall` | `"sandstone"` | reunat ja mesat |
| `floor` | `"dune"` | hiekka |
| `width` | `90` | leveys |
| `height` | `56` | korkeus |

**Esimerkit** (`love . --preview desert`):

*dunes*  
![desert/dunes](docs/generators/desert__dunes.png)

*badlands*: `mesas = 0.62, ore = 0.2, salt = 0.1`  
![desert/badlands](docs/generators/desert__badlands.png)

*salt_flats*: `mesas = 0.88, oasis = false, salt = 0.4`  
![desert/salt_flats](docs/generators/desert__salt_flats.png)


## dungeon

```
Huoneet ja labyrintti (Bob Nystromin "Rooms and Mazes"):
  1. huoneita satunnaisiin paikkoihin, ei päällekkäin
  2. välit täytetään labyrintilla
  3. alueet yhdistetään liitoskohdista (ovet), välillä ylimääräisiäkin
  4. umpikujat karsitaan pois
Tuloksena on luolasto, jossa huoneita yhdistävät mutkittelevat käytävät.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `roomTries` | `120` | huoneyrityksiä |
| `roomMin` | `2` | huoneen minimikoko (solua, 1 solu = 2 ruutua) |
| `roomMax` | `5` | huoneen maksimikoko (solua) |
| `windiness` | `0.6` | käytävien mutkaisuus (0..1) |
| `extraDoors` | `0.04` | ylimääräisten ovien todennäköisyys (silmukat) |
| `removeDeadEnds` | `true` | karsitaanko umpikujat |
| `wall` | `"wall"` | seinä |
| `floor` | `"floor"` | käytävän lattia |
| `roomFloor` | `"floor_alt"` | huoneen lattia |
| `door` | `"rubble"` | ovikohdan ruutu |
| `width` | `81` | leveys (pariton) |
| `height` | `51` | korkeus (pariton) |

**Esimerkit** (`love . --preview dungeon`):

*classic*  
![dungeon/classic](docs/generators/dungeon__classic.png)

*many_rooms*: `extraDoors = 0.08, roomMax = 3, roomMin = 1, roomTries = 400`  
![dungeon/many_rooms](docs/generators/dungeon__many_rooms.png)

*big_halls*: `roomMax = 8, roomMin = 3, roomTries = 60, windiness = 0.2`  
![dungeon/big_halls](docs/generators/dungeon__big_halls.png)

*ruined_station*: `door = "metal_floor", extraDoors = 0.15, floor = "metal_floor", roomFloor = "hazard_floor", wall = "metal_wall"`  
![dungeon/ruined_station](docs/generators/dungeon__ruined_station.png)


## forest

```
Metsä: puut kohinan mukaan, aukiot, joki ja polut.

  1. Tiheyskenttä fraktaalikohinasta: siellä missä kohina on korkea, on
     tiheää metsää, matalissa kohdissa aukioita.
  2. Puut Poisson-levityksellä: tasainen mutta luonnollinen hajonta, ei
     ruudukkoa. Tiheys säätää puiden välimatkaa.
  3. Pensaat (estävät näkyvyyden, mutta läpi pääsee) ja kukat.
  4. Joki: mutkitteleva satunnaiskävely reunasta reunaan, rannoilla hiekkaa.
  5. Polut aukioiden välillä A*-haulla puiden välistä.
  6. Lopuksi yhdistäminen: joen yli tulee silta.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `scale` | `14` | kohinan mittakaava: isompi = isommat metsiköt ja aukiot |
| `density` | `0.55` | puuston yleistiheys (0..1) |
| `clearing` | `0.35` | kohinan raja, jonka alapuolella on aukiota (ytimen raja = 1 - density * 0.45) |
| `treeSpacing` | `1.3` | puiden minimiväli tiheimmässä kohdassa (ruutuina) |
| `bushes` | `0.06` | pensaiden määrä |
| `flowers` | `0.05` | kukkien määrä aukioilla |
| `river` | `true` | tehdäänkö joki |
| `riverWidth` | `1.5` | joen leveys (säde) |
| `riverWander` | `0.35` | joen mutkaisuus |
| `paths` | `4` | polkujen määrä aukioiden välillä |
| `carve` | `"path"` | yhdistämisessä kaivettava ruutu |
| `carveOver` | `{ deep_water = bridge, water = bridge }` | mitä tulee veden kohdalle |
| `wall` | `"tree"` | reunojen ruutu |
| `floor` | `"grass"` | maa |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview forest`):

*mixed*  
![forest/mixed](docs/generators/forest__mixed.png)

*dense*: `clearing = 0.25, density = 0.8, paths = 6, treeSpacing = 1.2`  
![forest/dense](docs/generators/forest__dense.png)

*glades*: `clearing = 0.5, density = 0.4, river = false, scale = 10`  
![forest/glades](docs/generators/forest__glades.png)

*riverlands*: `density = 0.45, riverWander = 0.5, riverWidth = 2.5`  
![forest/riverlands](docs/generators/forest__riverlands.png)


## honeycomb

```
Mehiläiskenno: kuusikulmaiset kennot ja niiden läpi labyrintti.

Kennojen keskipisteet ovat kuusikulmiohilassa, ja jokainen ruutu kuuluu
lähimpään keskipisteeseen. Kennojen väliset rajat ovat vahaseiniä. Kennoista
tehdään labyrintti (syvyyshaku kuusikulmionaapureiden kautta), ja
yhdistettyjen kennojen väliin avataan aukko. Osa kennoista on hunajaa.

Tarinan mehiläis-/ampiaispesä: liike kuusikulmioruudukolla.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `cellSize` | `4.2` | kennon säde ruutuina |
| `braid` | `0.15` | ylimääräisten aukkojen osuus |
| `honey` | `0.15` | hunajalla täytettyjen kennojen osuus |
| `wallWidth` | `1.8` | vahaseinän paksuus |
| `doorWidth` | `0.6` | aukon puolileveys kennojen välissä |
| `wall` | `"wax_wall"` | vahaseinä |
| `floor` | `"floor"` | kennon lattia |
| `honeyFloor` | `"honey"` | hunajakenno |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview honeycomb`):

*hive*  
![honeycomb/hive](docs/generators/honeycomb__hive.png)

*small_cells*: `braid = 0.05, cellSize = 3.4, wallWidth = 1.5`  
![honeycomb/small_cells](docs/generators/honeycomb__small_cells.png)

*big_cells*: `braid = 0.3, cellSize = 6, honey = 0.3`  
![honeycomb/big_cells](docs/generators/honeycomb__big_cells.png)


## life

```
Life-tyyppiset soluautomaatit sellaisinaan: mikä tahansa sääntö
muodossa B.../S..., ja näkyvät rakenteet syntyvät säännöstä itsestään.

Kiinnostavia sääntöjä:
  B3/S12345     "Maze": kasvaa labyrinttimaisiksi käytäviksi
  B3/S1234      "Mazectric": suorempia käytäviä
  B3/S45678     "Coral": korallimaisia kasvustoja
  B3678/S34678  "Day & Night": isoja symmetrisiä möhkäleitä
  B4678/S35678  "Anneal": pyöristyneitä saarekkeita
  B35678/S5678  "Diamoeba": timanttimaisia amebaa
  B1357/S1357   "Replicator": monistaa kuvion, yhdestä solusta fraktaali

Alkutila voi olla satunnainen (fill) koko kartalla tai vain keskellä
(seedArea), jolloin rakenne kasvaa keskeltä ulospäin.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `rule` | `"B3/S12345"` | sääntö |
| `fill` | `0.5` | alkutäytön elävien osuus siemenalueella |
| `seedArea` | `0.25` | siemenalueen koko (osuus kartasta keskeltä, 1 = koko kartta) |
| `generations` | `200` | sukupolvia |
| `alive` | `"wall"` | mitä elävä solu on: wall tai floor |
| `neighborhood` | `"moore"` | moore (8 naapuria) tai vonneumann (4) |
| `wall` | `"wall"` | seinäruutu |
| `floor` | `"floor"` | lattiaruutu |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview life`):

*maze*: `rule = "B3/S12345", seedArea = 0.3`  
![life/maze](docs/generators/life__maze.png)

*mazectric*: `rule = "B3/S1234", seedArea = 0.3`  
![life/mazectric](docs/generators/life__mazectric.png)

*coral*: `alive = "wall", fill = 0.5, floor = "sand", generations = 90, rule = "B3/S45678", seedArea = 0.2, wall = "rock"`  
![life/coral](docs/generators/life__coral.png)

*day_and_night*: `alive = "wall", fill = 0.5, generations = 120, rule = "B3678/S34678", seedArea = 1`  
![life/day_and_night](docs/generators/life__day_and_night.png)

*anneal*: `alive = "wall", fill = 0.5, generations = 40, rule = "B4678/S35678", seedArea = 1`  
![life/anneal](docs/generators/life__anneal.png)

*diamoeba*: `alive = "wall", fill = 0.5, floor = "slime", generations = 60, rule = "B35678/S5678", seedArea = 1, wall = "fungus_wall"`  
![life/diamoeba](docs/generators/life__diamoeba.png)

*replicator*: `alive = "wall", floor = "ice", generations = 23, rule = "B1357/S1357", seedArea = 0, wall = "crystal"`  
![life/replicator](docs/generators/life__replicator.png)


## maze

```
Labyrintit. Labyrintti tehdään ensin solujen verkkona (mitkä solut ovat
yhteydessä toisiinsa) ja maalataan sitten karttaan halutulla käytävän
leveydellä. Algoritmi määrää labyrintin luonteen:

  backtracker  syvyyshaku: pitkiä mutkittelevia käytäviä, vähän umpikujia
  prim         paljon lyhyitä umpikujia, "pörröinen"
  growing_tree backtrackerin ja primin välimuoto (newest = 0..1)
  kruskal      satunnaiset seinät auki: tasainen, paljon lyhyitä haaroja
  wilson       tasajakautunut: jokainen mahdollinen labyrintti yhtä todennäköinen
  binary_tree  vinouma koilliseen: pohjois- ja itäreunalla suorat käytävät
  sidewinder   vaakasuuntaisia juoksuja, pohjoisreuna suora
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `algorithm` | `"backtracker"` | backtracker | prim | growing_tree | kruskal | wilson | binary_tree | sidewinder |
| `newest` | `0.75` | growing_tree: todennäköisyys jatkaa uusimmasta solusta (1 = backtracker, 0 = prim) |
| `corridor` | `1` | käytävän leveys ruutuina |
| `braid` | `0` | osuus umpikujista, joihin puhkaistaan lisäyhteys (0..1, silmukat) |
| `sparse` | `0` | montako kertaa umpikujat karsitaan pois (harvempi labyrintti) |
| `wall` | `"wall"` | seinäruutu |
| `floor` | `"floor"` | lattiaruutu |
| `width` | `61` | leveys ruutuina |
| `height` | `41` | korkeus ruutuina |

**Esimerkit** (`love . --preview maze`):

*backtracker*: `algorithm = "backtracker"`  
![maze/backtracker](docs/generators/maze__backtracker.png)

*prim*: `algorithm = "prim"`  
![maze/prim](docs/generators/maze__prim.png)

*growing_tree*: `algorithm = "growing_tree", newest = 0.5`  
![maze/growing_tree](docs/generators/maze__growing_tree.png)

*kruskal*: `algorithm = "kruskal"`  
![maze/kruskal](docs/generators/maze__kruskal.png)

*wilson*: `algorithm = "wilson"`  
![maze/wilson](docs/generators/maze__wilson.png)

*binary_tree*: `algorithm = "binary_tree"`  
![maze/binary_tree](docs/generators/maze__binary_tree.png)

*sidewinder*: `algorithm = "sidewinder"`  
![maze/sidewinder](docs/generators/maze__sidewinder.png)

*wide_braided*: `algorithm = "backtracker", braid = 0.6, corridor = 2`  
![maze/wide_braided](docs/generators/maze__wide_braided.png)

*sparse*: `algorithm = "prim", braid = 0.3, sparse = 6`  
![maze/sparse](docs/generators/maze__sparse.png)


## mine

```
Kaivos: siirtokunnan ensimmäinen rakennelma robottiajalta.

Vaakasuorat kaivostasot (kiskoineen) eri syvyyksillä, pystykuilut niiden
välillä, sivuperät, jotka haarautuvat tasoista, ja malmitaskut perien
päissä. Osa käytävistä on sortunut. Tasot mutkittelevat hieman, koska
ne seuraavat malmisuonta.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `levels` | `4` | kaivostasojen määrä |
| `shafts` | `3` | pystykuiluja |
| `drifts` | `0.08` | sivuperän todennäköisyys tason ruudulla |
| `driftLength` | `7` | sivuperän keskipituus |
| `orePockets` | `0.6` | todennäköisyys malmitaskulle perän päässä |
| `caveIns` | `0.15` | sortumien todennäköisyys käytävän osalla |
| `wander` | `0.25` | tasojen mutkaisuus |
| `wall` | `"rock"` | kallio |
| `floor` | `"floor"` | käytävä |
| `rail` | `"rail"` | kiskot |
| `ore` | `"crystal"` | malmi |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview mine`):

*old_mine*  
![mine/old_mine](docs/generators/mine__old_mine.png)

*deep_mine*: `drifts = 0.12, levels = 6, shafts = 4`  
![mine/deep_mine](docs/generators/mine__deep_mine.png)

*collapsed*: `caveIns = 0.45, drifts = 0.05`  
![mine/collapsed](docs/generators/mine__collapsed.png)


## none

```
Ei generoi mitään: kartta on pelkkä täyttö ja Tiled-palat.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `width` | `41` | leveys ruutuina |
| `height` | `31` | korkeus ruutuina |


## physarum

```
Limasieniverkosto (Physarum polycephalum, Jeff Jonesin agenttimalli).

Tarinassa limasieniverkosto on järjestelmän reititysalgoritmi. Oikea
limasieni ratkaisee labyrintteja ja rakentaa ruoanlähteiden välille
tehokkaan verkon (kuuluisa koe, jossa se toisti Tokion raideverkon).

Malli: tuhannet pienet agentit liikkuvat, jättävät jälkeensä hajua ja
kääntyvät kohti voimakkainta hajua kolmella "tuntosarvella". Haju leviää ja
haihtuu. Ruoanlähteet erittävät hajua koko ajan. Lopuksi voimakkaimmat
hajureitit muuttuvat käytäviksi ja ruoanlähteet kammioiksi.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `resolution` | `3` | simulaation tarkkuus: montako simulaatiopikseliä per ruutu |
| `agents` | `0.1` | agenttien määrä suhteessa simulaatiopikseleihin |
| `steps` | `220` | simulaatioaskeleet |
| `sensorAngle` | `0.785` | tuntosarvien kulma (radiaaneina, 0.785 = 45°) |
| `sensorDistance` | `2.5` | tuntosarvien pituus (ruutuina) |
| `turn` | `0.785` | kääntymiskulma askeleella (radiaaneina) |
| `speed` | `1` | agentin nopeus (simulaatiopikseliä per askel) |
| `decay` | `0.8` | hajun säilyminen askeleella (0..1, pienempi = ohuemmat suonet) |
| `food` | `7` | ruoanlähteiden määrä |
| `foodStrength` | `8` | ruoanlähteen hajun voimakkuus |
| `openRatio` | `0.2` | osuus ruuduista, joista tulee käytävää (voimakkain haju) |
| `wall` | `"fungus_wall"` | seinä |
| `floor` | `"slime"` | käytävä |
| `chamberFloor` | `"moss"` | ruoanlähteen kammio |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview physarum`):

*network*  
![physarum/network](docs/generators/physarum__network.png)

*fine_veins*: `decay = 0.7, food = 10, openRatio = 0.16`  
![physarum/fine_veins](docs/generators/physarum__fine_veins.png)

*wide_channels*: `decay = 0.88, food = 5, openRatio = 0.3, sensorDistance = 4`  
![physarum/wide_channels](docs/generators/physarum__wide_channels.png)

*no_food*: `food = 0, openRatio = 0.22, steps = 300`  
![physarum/no_food](docs/generators/physarum__no_food.png)


## rooms

```
Huoneet ja käytävät rotLove-kirjaston generaattoreilla.
  digger  huoneita ja käytäviä, jotka "kaivetaan" toisistaan
  uniform huoneet tasaisesti, käytävät niiden välissä
  rogue   klassinen Rogue: ruudukko huoneita
  brogue  Broguen tyyliset ristin- ja pyöreät huoneet
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `algorithm` | `"digger"` | digger | uniform | rogue | brogue |
| `dugPercentage` | `0.25` | digger/uniform: kaivettava osuus |
| `wall` | `"wall"` | seinä |
| `floor` | `"floor"` | lattia |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview rooms`):

*digger*  
![rooms/digger](docs/generators/rooms__digger.png)

*uniform*: `algorithm = "uniform", dugPercentage = 0.3`  
![rooms/uniform](docs/generators/rooms__uniform.png)

*rogue*: `algorithm = "rogue"`  
![rooms/rogue](docs/generators/rooms__rogue.png)

*brogue*: `algorithm = "brogue", floor = "ruin_floor", wall = "ruin_wall"`  
![rooms/brogue](docs/generators/rooms__brogue.png)


## ruins

```
Rauniokaupunki: korttelit binääriavaruuden jaolla (BSP), rakennukset
kortteleihin, sitten aika tekee tehtävänsä.

  1. Kartta jaetaan rekursiivisesti kortteleiksi, väliin jäävät kadut.
  2. Korttelissa on rakennus (seinät, ovi) tai aukio.
  3. Rappeutuminen: seiniä sortuu satunnaisesti, ja sortunut seinä on
     soraa. Osa rakennuksista on romahtanut kokonaan.
  4. Kasvillisuus valtaa kohinan mukaan: sammal, ruoho, pensaat ja puut.

Tarinassa kaupunki on suurelta osin raunioina, ja ihmiset asuvat saarekkeina
toimivan infrastruktuurin ympärillä.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `minBlock` | `7` | korttelin minimikoko |
| `street` | `2` | kadun leveys |
| `plazas` | `0.12` | aukioiden osuus kortteleista |
| `decay` | `0.15` | seinien sortumisen todennäköisyys |
| `collapsed` | `0.12` | kokonaan romahtaneiden rakennusten osuus |
| `overgrowth` | `0.45` | kasvillisuuden määrä (0..1) |
| `wall` | `"ruin_wall"` | seinä |
| `floor` | `"ruin_floor"` | katu ja lattia |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview ruins`):

*overgrown*  
![ruins/overgrown](docs/generators/ruins__overgrown.png)

*fresh_ruins*: `collapsed = 0.03, decay = 0.04, overgrowth = 0.15`  
![ruins/fresh_ruins](docs/generators/ruins__fresh_ruins.png)

*reclaimed*: `collapsed = 0.3, decay = 0.3, overgrowth = 0.8`  
![ruins/reclaimed](docs/generators/ruins__reclaimed.png)

*dense_district*: `minBlock = 5, plazas = 0.05, street = 1`  
![ruins/dense_district](docs/generators/ruins__dense_district.png)


## turmite

```
Turmiitit eli "Langtonin muurahaiset": minotaurin kaivusääntö.

Tarinassa labyrintti on minotaurin kaivusäännön sivutuote, kuin
soluautomaatti. Turmiitti on täsmälleen sellainen: kaivaja katsoo ruudun
tilaa, kääntyy säännön mukaan, muuttaa ruudun tilaa ja liikkuu eteenpäin.
Yksinkertaisesta säännöstä syntyy kaaosta, symmetriaa tai "moottoriteitä".

Sääntö on merkkijono: kirjain kerrallaan jokaiselle ruudun tilalle.
  R = käänny oikealle, L = vasemmalle, N = suoraan, U = takaisin
"RL" on Langtonin muurahainen, "LLRR" kasvaa symmetriseksi sydämeksi,
"LRRRRRLLR" täyttää neliöitä, "RRLLLRLLLRRR" kasvattaa kolmion.

Tila 0 = koskematon kallio. Muut tilat maalataan lattioiksi, joten myös
se, mitä kaivaja on käynyt läpi, näkyy kuviossa. Kun sääntö palauttaa
ruudun tilaan 0, se on "rakentajan korjaama" seinä.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `rule` | `"LLRR"` | kääntösääntö (R, L, N, U) jokaiselle tilalle |
| `diggers` | `1` | kaivajien määrä (aloittavat keskeltä tai satunnaisista paikoista) |
| `steps` | `12000` | askeleita yhteensä |
| `step` | `2` | askeleen pituus: 1 = tiivis kuvio, 2 = käytävät ja seinät välissä |
| `spread` | `0` | kaivajien hajonta keskeltä (osuus kartasta) |
| `tiles` | `{ floor, rubble, floor_alt, earth_floor, moss, sand }` | tilojen 1, 2, 3... ruudut |
| `wall` | `"wall"` | seinäruutu (tila 0) |
| `width` | `81` | leveys |
| `height` | `51` | korkeus |

**Esimerkit** (`love . --preview turmite`):

*langton*: `rule = "RL", step = 1, steps = 11000`  
![turmite/langton](docs/generators/turmite__langton.png)

*cardioid*: `rule = "LLRR", steps = 20000`  
![turmite/cardioid](docs/generators/turmite__cardioid.png)

*squares*: `rule = "LRRRRRLLR", steps = 30000, tiles = { floor, floor_alt, rubble }`  
![turmite/squares](docs/generators/turmite__squares.png)

*triangle*: `rule = "RRLLLRLLLRRR", steps = 30000, tiles = { floor, floor_alt, rubble }`  
![turmite/triangle](docs/generators/turmite__triangle.png)

*chaos_digger*: `rule = "RLR", steps = 25000`  
![turmite/chaos_digger](docs/generators/turmite__chaos_digger.png)

*swarm*: `diggers = 6, rule = "RL", spread = 0.5, steps = 18000`  
![turmite/swarm](docs/generators/turmite__swarm.png)


## village

```
Kylä: aukio ja kaivo keskellä, talot sen ympärillä, pellot, kanatarha,
polut taloista aukiolle ja metsä reunoilla. Palauttaa olennot: asukkaat
talojensa oville, kanat tarhaan ja lehmät laitumelle.

Asukkaat annetaan kentän määrittelyssä:
  residents = { { name = "Old Aino", dialogue = "aino", sprite = 2 }, ... }
Tarinassa kyläläiset ovat maaseudun "koalitio", joka elää yksinkertaista
elämää eikä tiedä, mitä maan alla tapahtuu.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `houses` | `7` | talojen määrä (yritetään) |
| `fields` | `3` | peltojen määrä |
| `pen` | `true` | kanatarha |
| `chickens` | `8` | kanoja tarhaan |
| `cows` | `3` | lehmiä laitumelle |
| `forestDepth` | `4` | reunametsän paksuus |
| `residents` | `{  }` | asukkaat: { name, dialogue, sprite (1-5) } |
| `wall` | `"tree"` | reunan ruutu |
| `floor` | `"grass"` | maa |
| `carve` | `"path"` | yhdistämisen ruutu |
| `width` | `72` | leveys |
| `height` | `48` | korkeus |

**Esimerkit** (`love . --preview village`):

*village*  
![village/village](docs/generators/village__village.png)

*hamlet*: `fields = 2, height = 40, houses = 4, width = 56`  
![village/hamlet](docs/generators/village__hamlet.png)


## voronoi

```
Voronoi-luolat: satunnaiset pisteet, ja jokainen ruutu kuuluu lähimpään
pisteeseen. Solujen rajoista tulee seiniä, ja solujen välille avataan
käytävät virittävän puun mukaan (kaikkialle pääsee) sekä muutama
ylimääräinen. Lloyd-relaksaatio tasoittaa solujen kokoja.

Osa soluista saa erikoislattian (vesi, kuilu, sammal), joten syntyy
vaihtelevia "huoneita", jotka eivät ole suorakulmioita.
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `cells` | `40` | solujen määrä |
| `relax` | `2` | Lloyd-relaksaatiokierrokset (tasaisempi koko) |
| `wallWidth` | `1.7` | seinän paksuus solujen välissä |
| `doorWidth` | `1` | käytävän puolileveys |
| `extraDoors` | `0.2` | ylimääräiset yhteydet |
| `special` | `{ chasm = 0.05, moss = 0.12, water = 0.08 }` | erikoissolujen todennäköisyydet |
| `wall` | `"rock"` | seinä |
| `floor` | `"floor"` | lattia |
| `width` | `80` | leveys |
| `height` | `50` | korkeus |

**Esimerkit** (`love . --preview voronoi`):

*caverns*  
![voronoi/caverns](docs/generators/voronoi__caverns.png)

*many_small*: `cells = 90, doorWidth = 0.6, relax = 1`  
![voronoi/many_small](docs/generators/voronoi__many_small.png)

*few_big*: `cells = 14, extraDoors = 0.4, relax = 3, wallWidth = 2.4`  
![voronoi/few_big](docs/generators/voronoi__few_big.png)

*raw*: `cells = 45, relax = 0`  
![voronoi/raw](docs/generators/voronoi__raw.png)


## wfc

```
Wave Function Collapse (Maxim Guminin "overlapping model").

Generaattori oppii käsin piirretystä esimerkistä: esimerkistä poimitaan
kaikki N×N-kokoiset palat (myös käännettyinä ja peilattuina), ja lopputulos
kootaan niin, että jokainen sen N×N-pala esiintyy esimerkissä. Ruutu
kerrallaan valitaan se kohta, jossa on vähiten vaihtoehtoja, arvotaan pala
ja rajoitukset leviävät naapureihin (kuin sudokussa). Ristiriidan sattuessa
aloitetaan alusta.

Esimerkit ovat tekstiä: merkki = ruutu (legend). Oman esimerkin voi antaa
kentässä: sample = { "#####", "#...#", ... }, legend = { ["#"] = "wall", ... }
```

| Säätö | Oletus | Selitys |
|---|---|---|
| `sample` | `"rooms"` | esimerkki: rooms | caves | village | pipes, tai oma taulukko rivejä |
| `legend` | `nil` | omalle esimerkille: merkki -> ruutu |
| `N` | `3` | palan koko (2-4); isompi = uskollisempi esimerkille, hitaampi |
| `symmetry` | `8` | 1 = vain alkuperäinen, 2 = + peilaus, 8 = kaikki käännöt ja peilaukset |
| `tries` | `10` | uudelleenyrityksiä ristiriidan sattuessa |
| `wall` | `"rock"` | reunan ja epäonnistumisen täyte |
| `floor` | `"floor"` | yhdistämisen ruutu |
| `width` | `48` | leveys |
| `height` | `32` | korkeus |

**Esimerkit** (`love . --preview wfc`):

*rooms*: `floor = "metal_floor", sample = "rooms", wall = "metal_wall"`  
![wfc/rooms](docs/generators/wfc__rooms.png)

*caves*: `sample = "caves"`  
![wfc/caves](docs/generators/wfc__caves.png)

*village*: `floor = "path", sample = "village", symmetry = 2, wall = "tree"`  
![wfc/village](docs/generators/wfc__village.png)

*pipes*: `floor = "metal_floor", sample = "pipes", wall = "metal_wall"`  
![wfc/pipes](docs/generators/wfc__pipes.png)

