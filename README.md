# Pekka Poron Joulukuu selaimessa

Iltalehden ja Alexpressin joulukalenteripeli *Pekka Poron Joulukuu* (1995) toimii nyt suoraan selaimessa.

Alkuperäinen peli on tehty Macromedia Director 5:llä Windowsille. Tämä sivu ajaa alkuperäiset pelitiedostot
[ScummVM](https://www.scummvm.org/):n Director-moottorilla, joka on käännetty WebAssemblyksi.
Peliä ei ole kirjoitettu uudelleen: kaikki grafiikka, äänet ja tehtävät tulevat alkuperäiseltä CD-levyltä.

## Pelaaminen

1. Avaa `index.html` www-palvelimen kautta (katso alta).
2. Lataa pelin levykuva **JOULUKUU.iso** (313 Mt) Internet Archivesta:
   <https://archive.org/details/JOULUKUU>
3. Valitse ladattu tiedosto sivulla (tai pudota se pelialueelle).

Sivu purkaa levykuvan selaimessa ja käynnistää pelin. Jos *Muista levykuva tällä laitteella* on valittuna,
selain säilyttää levykuvan omaan tallennustilaansa, ja seuraavalla kerralla peli käynnistyy **Pelaa**-napista.

Levykuvaa ei ole tässä repossa, koska pelin oikeudet kuuluvat sen julkaisijoille. Selain ei myöskään saa
ladata sitä suoraan archive.orgista toiselle sivustolle, joten tiedosto valitaan itse.

### Paikallisesti

```sh
python3 -m http.server 8000
# avaa http://localhost:8000/
```

(Pelkkä `index.html`-tiedoston tuplaklikkaus ei riitä, koska selain ei lataa WebAssemblyä `file://`-osoitteesta.)

### GitHub Pages

Asetukset → Pages → *Deploy from a branch* → haara ja juurikansio `/`. Sivu toimii sellaisenaan.

## Mitä testattiin

Chromiumissa: aloitusvalikko, Joulukalenteri, nimen kirjoittaminen vieraskirjaan, kalenterin hissi ja
luukku 1 sekä uudelleenkäynnistys tallennetulla levykuvalla. Kaikkia 24 luukkua, kauppaa ja jouluperinteiden
tietopakettia ei ole käyty läpi. ScummVM:n Director 5 -tuki on vielä kehityksessä, joten jokin kohta voi
toimia väärin.

## Tiedostot

| Tiedosto | Mitä |
| --- | --- |
| `index.html` | Käynnistyssivu: levykuvan valinta, ISO 9660 -purku, ScummVM:n käynnistys |
| `scummvm.js`, `scummvm.wasm` | ScummVM (vain Director-moottori) WebAssemblynä |
| `extra-data.js` | Director-moottorin datatiedostot (Mac-käyttöliittymä, fontit, merkistöt) base64-muodossa |
| `data/` | ScummVM:n käyttöliittymäteemat, käännökset ja ohje (valinnaisia) |
| `scummvm-build/build.sh` | Skripti, jolla `scummvm.*` ja `data/` rakennetaan uudelleen |
| `scummvm-build/selain-koukut.patch` | Pieni muutos ScummVM:ään (alla) |
| `COPYING.ScummVM` | ScummVM:n GPL-lisenssi |

## ScummVM-muutokset

ScummVM on käännetty lähdekoodista (commit `c9b53dce527cdd23c192cf06b94e7a11dd5c18f3`, GPLv3+) tiedoston
`scummvm-build/selain-koukut.patch` muutoksilla:

- sivu voi antaa käynnistysargumentit (`window.scummvmArgs`) ja kirjoittaa pelitiedostot ScummVM:n
  tiedostojärjestelmään ennen käynnistystä (`window.scummvmMount`)
- MIDI-lupakysely ohitetaan (`window.scummvmNoMidi`), koska peli ei tarvitse sitä
- jos selain ei salli IndexedDB:tä, asetukset ja tallennukset pidetään muistissa sen sijaan, että
  käynnistys kaatuisi

Pelitiedostot © 1995 Alexpress Oy / Iltalehti.
