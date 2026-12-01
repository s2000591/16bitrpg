# Moottori

Kuvaus siitä, mitä moottori tekee ja miten. Moottori on tehty
mahdollisimman joustavaksi, koska kaikkea pelin tarvitsemaa ei vielä tiedetä:
uusi olento, käytös, kenttä tai karttageneraattori lisätään omana
tiedostonaan, eikä moottorin ytimeen tarvitse koskea.

## Yleiskuva

```mermaid
flowchart TD
    main[main.lua<br/>skaalaus, syöte, kuuma lataus] --> states[Pelitilat<br/>states/play, states/pause]
    states --> level[Kenttä<br/>engine/level.lua]
    level --> map[Kartta<br/>engine/tilemap.lua]
    level --> bump[Törmäykset<br/>bump]
    level --> ecs[Olennot ja järjestelmät<br/>tiny-ecs]
    mapgen[Karttageneraattorit<br/>engine/mapgen.lua] --> map
    tiled[Tiled-kartat .tmj<br/>engine/tiled.lua] --> mapgen
    prefabs[Olennot datana<br/>data/entities/*.lua] --> ecs
    behav[Käytökset<br/>behaviours/*.lua] --> ecs
    ecs <--> events[Tapahtumat ja liput<br/>engine/events, engine/flags]
    events --> rules[Pelin säännöt<br/>game/rules.lua]
    events --> hud[HUD ja viestit]
```

Yksi frame etenee näin:

1. `main.lua` päivittää syötteen (baton) ja nykyisen pelitilan.
2. Pelitila päivittää kentän. Kenttä ajaa järjestelmät tässä järjestyksessä:
   pelaajan ohjaus → käytökset → liike ja törmäykset → taistelu → ajastimet
   → elinajat → animaatiot.
3. Näkökenttä lasketaan uudelleen, jos pelaaja vaihtoi ruutua.
4. Kamera seuraa pelaajaa, ja kaikki piirretään pieneen virtuaaliresoluutioon,
   joka skaalataan ikkunaan (push).

## Kansiot

| Kansio | Mitä siellä on | Kuka muokkaa |
|---|---|---|
| `engine/` | Moottorin ydin | lähinnä tekoäly |
| `engine/generators/` | Karttageneraattorit | molemmat |
| `engine/systems/` | ECS-järjestelmät (liike, taistelu...) | lähinnä tekoäly |
| `behaviours/` | Olentojen käytös tilakoneina | **sinä** |
| `data/entities/` | Olentotyypit datana | **sinä** |
| `data/levels/` | Kenttien määrittelyt | **sinä** |
| `data/maps/` | Tiled-kartat (.tmj) | **sinä** (Tiledillä) |
| `game/` | Pelin säännöt: havaintoloki, questit, liput | molemmat |
| `data/dialogue/`, `data/quests/`, `data/puzzles/` | Dialogit, tehtävät, soluautomaattipuzzlet | **sinä** |
| `engine/simulations/` | Kenttäsimulaatiot | molemmat |
| `states/` | Pelitilat: peli, tauko, dialogi, melodia, soluautomaattipääte | molemmat |
| `assets/` | Grafiikka ja äänet | **sinä** |
| `lib/` | Ulkoiset kirjastot (älä muokkaa) | – |
| `tests/` | Automaattitestit ja automaattiajo | – |
| `tools/` | Apuskriptit (paikkamerkkigrafiikka) | – |

## Olennot

Olento on pelkkä taulu **komponentteja**. Järjestelmät käsittelevät olentoja,
joilla on tietyt komponentit: esim. liikejärjestelmä kaikkia, joilla on `pos`
ja `vel`. Tämä on ECS-malli (entity–component–system, kirjasto tiny-ecs).

Olentotyyppi kirjoitetaan tiedostoon `data/entities/<nimi>.lua`:

```lua
-- data/entities/rat.lua
return {
    extends = "creature",          -- perii creature.lua:n komponentit
    behaviour = "rat",             -- behaviours/rat.lua
    speed = 40,
    size = { w = 8, h = 6 },
    faction = "prey",
    health = { hp = 1 },
    sprite = { ... },
}
```

Uusi olento kenttään: `level:spawn("rat", x, y)`, Tiled-objekti, jonka
*Class* on `rat`, tai kenttämäärittelyn `spawns`-lista.

### Komponentit

| Komponentti | Merkitys |
|---|---|
| `pos = {x, y}` | Sijainti (törmäyslaatikon vasen yläkulma, pikseleinä). Asetetaan automaattisesti |
| `size = {w, h}` | Törmäyslaatikon koko |
| `vel = {x, y}` | Nopeus px/s. Käytökset ja ohjaus asettavat, liike toteuttaa |
| `speed` | Perusnopeus |
| `collider = {}` | Mukana törmäyksissä. `blocks = true`: muut eivät pääse läpi, `ghost = true`: kulkee seinien läpi |
| `player = true` | Pelaajan ohjaama |
| `behaviour = "nimi"` | Käytös tiedostosta `behaviours/nimi.lua` |
| `faction` | Vahinko osuu vain eri factioniin (player, prey, beast...) |
| `health = {hp, invulnTime}` | Terveys. invulnTime = haavoittumattomuus osuman jälkeen |
| `attack = {hitbox, reach, cooldown}` | Pelaajan hyökkäys |
| `damage = {amount, knockback}` | Iskualue: vahingoittaa kerran jokaista, johon osuu |
| `contactDamage = {amount, knockback, active}` | Kosketus vahingoittaa, kun `active` |
| `lifetime` | Sekunteja, sitten olento poistuu (efektit) |
| `sprite = {...}` | Kuva ja animaatiot (anim8), ks. `engine/systems/animation.lua` |
| `shape = {kind, color, fade}` | Paikkamerkki ilman kuvaa |
| `z` | Piirtokerros (isompi päällä) |
| `deathEffect` | Kuollessa syntyvä olento (esim. "puff") |
| `logText`, `displayName` | Havaintolokin teksti ja nimi |
| `tags` | Automaattisesti `{<prefabin nimi> = true}`. Haut käyttävät tageja |
| `anim` | Käytös voi pakottaa animaation (esim. "stunned") |

Prefabiin voi lisätä myös omia kenttiä (esim. minotaurin `chargeSpeed`), ja
käytös lukee ne. Säätöarvot kannattaa pitää prefabissa, ei käytöskoodissa.

## Käytökset

Käytös on tilakone tiedostossa `behaviours/<nimi>.lua`. Tämä on se osa, jota
sinä muokkaat. Tiedostot latautuvat pelin ollessa käynnissä uudelleen
heti tallennuksen jälkeen (lurker), joten käytöstä voi säätää ilman
uudelleenkäynnistystä.

```lua
local steer = require("engine.steer")

local B = {}
B.initial = "idle"

B.states = {
    idle = {
        update = function(e, dt, level, brain)
            if level:findNearest(e, "player", 40) then return "flee" end
        end,
    },
    flee = {
        enter = function(e, level, brain) ... end,   -- valinnainen
        update = function(e, dt, level, brain)
            steer.moveAway(e, steer.center(level.player))
            if brain.time > 2 then return "idle" end    -- brain.time = aika tilassa
        end,
        exit = function(e, level, brain) ... end,     -- valinnainen
    },
}

-- Valinnaiset koukut. Palauttamalla tilan nimen voi vaihtaa tilaa.
function B.onHitWall(e, tx, ty, normal, level, brain) end
function B.onTouch(e, other, level, brain) end
function B.onHurt(e, amount, source, level, brain) end
function B.onDeath(e, killer, level, brain) end

return B
```

`brain` on olennon oma muisti: siihen voi tallentaa mitä tahansa (kohde,
reitti, ajastimia).

### Mitä käytös voi tehdä

Liike (`engine/steer.lua`):
`steer.moveTowards(e, x, y)`, `steer.moveAway(e, x, y)`,
`steer.moveDir(e, dx, dy)`, `steer.stop(e)`, `steer.followPath(e, path)`,
`steer.center(e)`, `steer.distance(a, b)`, `steer.dirTo(e, x, y)`.

Kenttä (`level`):

| Funktio | Mitä tekee |
|---|---|
| `level:findNearest(e, "rat", säde, mustSee)` | Lähin olento, jolla tagi |
| `level:nearby(x, y, säde, ehto)` | Kaikki olennot säteellä, lähin ensin |
| `level:canSee(a, b)` | Näköyhteys |
| `level:path(e, x, y)` | A*-reitti pisteeseen (rotLove) |
| `level:spawn(nimi, x, y, lisät)` | Luo olennon |
| `level:remove(e)`, `level:kill(e, tappaja)` | Poistaa olennon |
| `level:hurt(e, määrä, lähde, tönäisy)` | Vahinko |
| `level:dig(tx, ty)` | Kaivaa seinän (jos `diggable`) |
| `level:message(teksti)` | Viesti ruudulle |
| `level.map` | Kartta: `isSolid`, `isOpaque`, `is(tx, ty, "wall")`, `set`, `toTile`, `tileCenter` |
| `level.rng` | Satunnaisluvut (kentän siemenestä) |
| `level.events`, `level.flags` | Tapahtumat ja liput |

## Kartat

Kaikki kartat ovat moottorin sisällä samaa muotoa (`TileMap`): ruudukko,
jossa on yksi tai useampi kerros. Ruutujen ominaisuudet tulevat
tilesetistä (`assets/tiles/tileset.tsj`), jota voi muokata Tiledissä:

| Ominaisuus | Merkitys |
|---|---|
| `name` | Nimi, jolla koodi ja generaattorit viittaavat ruutuun ("wall", "floor") |
| `solid` | Ei voi kulkea läpi |
| `opaque` | Estää näkyvyyden (oletuksena sama kuin solid) |
| `diggable` | Voi kaivaa (päästäiset, minotaurin ryntäys) |

Kartta rakennetaan kenttämäärittelyn mukaan (`engine/mapgen.lua`):

1. Kartta täytetään (oletuksena seinällä).
2. Tiled-paloille (`stamps`) varataan paikat.
3. Generaattori tekee loput. Generaattoreita on 16 (labyrintit, luolat,
   soluautomaatit, metsä, limasieni, kristallit, muurahaispesä, rauniot...),
   ja ne on kuvattu kuvineen ja säätöineen tiedostossa
   **[GENERATORS.md](GENERATORS.md)**.
4. Tiled-palat leimataan paikoilleen. Palan objektikerroksen objektit
   syntyvät olentoina (*Class* = prefabin nimi), ja `player_start` on
   aloituspiste.
5. Lopuksi varmistetaan, että joka paikkaan pääsee: erilliset alueet
   yhdistetään kaivamalla lyhin reitti.

Koko kartan voi tehdä myös pelkästään Tiledissä: `map = { tiled = "data/maps/x.tmj" }`.

Uusi generaattori on yksi tiedosto `engine/generators/<nimi>.lua`
(ks. GENERATORS.md). Apuvälineet (soluautomaatit, kohina, Poisson-levitys,
reitinhaku) ovat tiedostossa `engine/grid.lua`.

**Tiledin asetukset:** kartan tiedostomuoto JSON (.tmj), tile layerin muoto
CSV, ortogonaalinen, ei ääretön. Käytä tilesettiä `assets/tiles/tileset.tsj`.

## Kentät

```lua
-- data/levels/labyrinth_test.lua
return {
    name = "Labyrinth (test)",
    map = {
        generator = "maze", width = 61, height = 41, braid = 0.15,
        stamps = { { tiled = "data/maps/center_room.tmj", at = "center" } },
    },
    seed = nil,               -- nil = eri joka kerta
    playerStart = { 1, 1 },
    fov = { radius = 9 },     -- näkökenttä; poista, niin kaikki näkyy
    spawns = { { prefab = "rat", count = 14, minDistance = 8 } },
}
```

## Tapahtumat ja liput

Olennot ja järjestelmät eivät kutsu toisiaan suoraan, vaan lähettävät
tapahtumia. Näin uusia asioita (questit, ääniohjaus, adaptiivinen musiikki,
saavutukset) voi kytkeä peliin purkamatta mitään.

```lua
events.on("entity_died", function(e, killer) ... end)
events.emit("cable_break_found")
```

Moottorin tapahtumat:

| Tapahtuma | Parametrit |
|---|---|
| `level_loaded` | level |
| `entity_spawned` | e |
| `entity_damaged` | e, määrä, lähde |
| `entity_died` | e, tappaja |
| `player_died` | pelaaja, tappaja |
| `tile_dug` | tx, ty |
| `creature_first_seen` | e (havaintoloki) |
| `flag_changed` | nimi, arvo, vanha |
| `message` | teksti, sekunnit |
| `player_interact` | pelaaja |

Käytökset lähettävät omiaan, esim. `minotaur_windup`, `minotaur_stunned` ja
`shrew_disturbed`.

**Liput** (`engine/flags.lua`) ovat pysyvää tietoa siitä, mitä on tapahtunut:
`flags.set("minotaur_understood")`, `flags.get("seen.rat")`,
`flags.add("killed.rat")`. Questit ja dialogit rakentuvat näiden päälle, ja
ne on helppo tallentaa myöhemmin.

## Pelitilat

`hump.gamestate`: tilat ovat pinossa. Tauko (`states/pause.lua`) laitetaan
pelin päälle, ja peli jää alle pysähtyneenä. Samalla tavalla tehdään
myöhemmin valikko, depot ja dialogi.

## Näkökenttä

Precise shadowcasting (rotLove). Lasketaan pelaajan ruudusta, kun pelaaja
vaihtaa ruutua. Näkyvät ruudut piirretään kirkkaina, aiemmin nähdyt
himmeinä, eikä näkymättömiä olentoja piirretä. Ensimmäistä kertaa nähty
olentotyyppi lähettää `creature_first_seen`, josta havaintoloki kirjoittaa
merkinnän.

## Resoluutio

`config.lua`: `gameWidth`, `gameHeight` ja `tileSize`. Kaikki piirretään
tähän kokoon ja skaalataan ikkunaan kokonaisluvuilla (terävät pikselit).
Nykyinen 480×270 on vain alkuarvo.

## Kirjastot

| Kirjasto | Käyttö |
|---|---|
| [tiny-ecs](https://github.com/bakpakin/tiny-ecs) | Olennot ja järjestelmät |
| [bump.lua](https://github.com/kikito/bump.lua) | Törmäykset, liukuminen seiniä pitkin |
| [anim8](https://github.com/kikito/anim8) | Sprite-animaatiot |
| [hump](https://github.com/vrld/hump) | Pelitilat, kamera, ajastimet, tapahtumat |
| [baton](https://github.com/tesselode/baton) | Syöte: näppäimistö ja peliohjain |
| [push](https://github.com/Ulydev/push) | Skaalaus |
| [rotLove](https://github.com/paulofmandown/rotLove) | Reitinhaku, näkökenttä, luola- ja huonegeneraattorit |
| [json.lua](https://github.com/rxi/json.lua) | Tiled-karttojen luku |
| [lurker](https://github.com/rxi/lurker) + [lume](https://github.com/rxi/lume) | Koodin uudelleenlataus lennossa |
| [inspect.lua](https://github.com/kikito/inspect.lua) | Taulujen tulostus debugatessa |

Tiled-karttojen lukemiseen ei käytetä STI-kirjastoa, koska generoidut ja
Tiled-kartat pitää pystyä yhdistämään yhdeksi kartaksi. Oma lukija on
lyhyt (`engine/tiled.lua`).

## Testaus

```
love . --test     automaattitestit
love . --smoke    lyhyt automaattiajo, joka ottaa kuvakaappaukset
love . --preview  generaattoreiden esikatselukuvat
love . --docs     kirjoittaa GENERATORS.md:n uudelleen
love . --tour     käy kaikki kentät läpi ja ottaa kuvat
```

Testit tarkistavat mm., että jokainen generaattori tekee yhtenäisen kartan,
olennot eivät synny eivätkä jää seinien sisään, kaivaminen päivittää
törmäykset ja 20 sekunnin simulaatio pyörii virheittä.

## Vuorovaikutus, dialogit ja tehtävät

- **Vuorovaikutus** (`engine/systems/interact.lua`, `engine/interactions.lua`):
  lähin olento, jolla on `interact = { kind, prompt, ... }`, näkyy
  kehotteena, ja E suorittaa sen. Lajit: `talk`, `lever`, `teleport`,
  `melody`, `automaton`, `read`, `resonate` ja `custom` (käytöksen
  `onInteract`). Uuden lajin saa lisäämällä funktion `interactions.handlers`-tauluun.
- **Poimittavat esineet**: `pickup = { item = "nut" }` kerätään
  koskettamalla. Esineet ovat lippuja (`item.nut`).
- **Dialogit** (`states/dialogue.lua`, `data/dialogue/*.lua`): solmut,
  valinnat, ehdot (`cond`) ja vaikutukset (`effect`).
- **Tehtävät** (`engine/quests.lua`, `data/quests/*.lua`): vaiheet
  tarkistetaan lipuista, HUD näyttää aktiiviset tehtävät.
- **Kenttien vaihto**: tapahtuma `change_level`. Teleportti on olento
  `teleporter`, ja jokaiseen kenttään tulee automaattisesti paluuteleportti.
- **Päälle avattavat tilat**: tapahtuma `push_state` (dialogi, melodia,
  soluautomaattipääte). Pelitila avaa ne päivityksen jälkeen.

## Puzzlet ja signaalit

`engine/signals.lua` + `engine/systems/puzzle.lua`: painelaatat, vivut,
ovet ja työnnettävät laatikot kytketään kanavien nimillä. Melodiakonsoli
(`states/melody.lua`) ja soluautomaattipääte (`states/automaton.lua`) ovat
myös kanavalähteitä. Lisää kohdassa [LEVELS.md](LEVELS.md#puzzlet).

## Ruutujen ominaisuudet

Tilesetin ominaisuudet ohjaavat pelimekaniikkaa: `solid`, `opaque`,
`diggable` (kaivaminen), `breakable` (robotin lyönti rikkoo), `slow`
(hidastaa) ja `slippery` (jää: liike liukuu).

## Kenttäsimulaatiot

Kentän `simulations`-lista käynnistää tiedostot `engine/simulations/<type>.lua`.
Jokainen simulaatio on olio, jolla on `update(dt)` ja valinnaisesti `draw`:

| Simulaatio | Mitä tekee |
|---|---|
| `living_maze` | soluautomaatti pyörii kartalla pelin aikana (seinät kasvavat ja sortuvat) |
| `rhythm` | kello lyö tahtia, männät liikkuvat iskuilla ja murskaavat, tapahtuma `beat` |
| `pheromones` | hajukentät muurahaisille; robotti voi jättää jäljen |
| `spread` | ruutu leviää naapureihin (home) |

## Valaistus

Kentän `darkness = 0..1` tekee kentästä pimeän. Valonlähde on olento, jolla on
`light = { radius, color, flicker }` (robotin lamppu, tulikärpäset,
kristallit, teleportit). Toteutus on tiedostossa `engine/lighting.lua`:
valokangas piirretään kertovalla sekoituksella.

## Ääni

`engine/audio.lua` syntetisoi äänet ohjelmallisesti: robotin summeri
(pentatoninen asteikko 1–5), rytmin tikitys ja kristallien kellot. Jos
äänilaitetta ei ole, äänet ovat hiljaa.

## Työkalut, ravintoverkko ja tehdas

- **Työkalut/aseet** (`engine/weapons.lua`): määrittelyt taulukossa, omistus
  lippuina (`weapon.drill`), Q vaihtaa. Uusi ase on yksi taulu `fire`-funktiolla.
- **Tainnutus**: `e.stunned = sekunnit` pysäyttää käytöksen (äänipulssi).
- **Ravintoverkko** (`engine/systems/lifecycle.lua`): `breeds` ja `hunger`.
  Tappaminen nollaa nälän, jos saalis on `eats`-listassa. Populaatiot
  kirjataan `level.population`-tauluun.
- **Pudotukset**: `drops = { "ore" }` syntyy kuollessa. Malmisuoni
  (`ore_vein`) pudottaa malmia, kun se kaivetaan.
- **Liukuhihnat ja kuumuus**: ruutujen ominaisuudet `conveyor = "n|e|s|w"`
  ja `hot`. `fireproof` suojaa kuumalta.
- **Sulatto** (`engine/simulations/smelter.lua`): suppilo → harkko ulostuloon.

## Robotin näkökulma

- **Robotin näkymä** (`render.robotView`): prefabin `robotLabel` tai
  factionin oletus. `hidden`-olennot näkyvät vain siinä.
- **Havaintoloki** (`states/log.lua`): katseluaika kertyy lippuihin
  `observed.<prefab>`.
- **Kieli** (`engine/language.lua`): `{sana}` dialogeissa, ja opitut sanat
  ovat lippuja `word.<sana>`.

## Pysyvä maailma ja tallennus

`engine/world.lua`: tilannekuva kentästä (ruudut ja olennot) kentästä
lähtiessä, palautus ja poissaoloajan nopea simulointi palatessa sekä
`save.json` (liput ja tilannekuvat). Kentän `persistent = false` ohittaa
muistin. T = aikakiihdytin, F8 = pyyhi.

## Ekosysteemin musiikki

`engine/music.lua`: kuudestoistaosasekvensseri. Tapahtumat (`EVENT_SOUNDS`)
soivat kvantisoituina, näkyvät olennot (`VOICES`) soittavat omia ääniään,
ja pohjana on pad ja basso sointukierrolla. Kentässä `music = { bpm,
scale, root, voices, events }` tai `music = false`. Omat samplet
`data/music/samples/<instrumentti>.wav`.

## Apurobottien ohjelmointi

`behaviours/programmable.lua`: `CONDITIONS` ja `ACTIONS` ovat tauluja,
joten uuden ehdon tai toiminnon saa lisäämällä funktion. Ohjelmointipääte
on `states/program.lua`.

## Rajoitukset ja seuraavat askeleet

- Yksi tileset kaikille kartoille.
- Ei vielä tallennusta eikä valikkoa. Liput on suunniteltu tallennettaviksi.
- Adaptiivinen musiikki: kerrokset, joiden voimakkuus seuraa tapahtumia
  (esim. `minotaur_windup`).
- Minotaurin ääniohjaus ja havaintoloki omana näkymänään.
- Grafiikka on paikkamerkkiä (`tools/make_placeholder_art.py`).
