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

## Ideoita jatkoon

- **Elävä labyrintti:** Maze-sääntöä (B3/S12345) ajetaan hitaasti pelin
  aikana, niin että seinät kasvavat ja muuttuvat. Rakentajat, jotka ovat
  menettäneet rytminsä.
- **Rytmikenttä:** soluautomaatti etenee musiikin tahdissa, yksi sukupolvi
  per tahti.
- **Muurahaispesän feromonit:** muurahaiset kulkevat physarum-tyylisillä
  hajujäljillä, ja pelaaja voi ohjata niitä hajulla.
- **Generaattoreiden yhdistely:** kenttä paloista, esim. metsä, jonka
  keskellä on raunioita, tai luola, johon on kaivettu kaivos.
- **Wave Function Collapse:** käsin piirretyistä esimerkeistä oppiva
  generaattori, esimerkiksi kylille ja avaruusasemalle.
