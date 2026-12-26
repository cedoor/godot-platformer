# Riccio

Giochino a piattaforme per provare Godot.

**[Gioca nel browser](https://cedoor.github.io/godot-platformer/)**

Un riccio corre, salta, raccoglie ghiande, schiaccia le lumache e arriva alla bandiera.

## Giocare

Apri `project.godot` con Godot 4.8 e premi **F5**.

- Frecce o A/D per muoversi, spazio, freccia su o W per saltare. Un salto breve premendo poco.
- Funziona anche con un controller. Sul telefono compaiono i tasti sullo schermo.

## Cambiare qualcosa

- **Livello:** `livelli/livello1.txt`, una lettera per mattonella. La legenda è in cima a `script/gioco.gd`.
- **Velocità e salto:** apri `scene/riccio.tscn`, seleziona Riccio, pannello Ispettore.
- **Disegni:** li crea il codice. Cambia `strumenti/disegni.gd`, poi:

```
godot --headless --script res://strumenti/disegni.gd
```

## Prova automatica

Controlla salto, blocchi, lumache e cadute, poi gioca il livello da sola fino alla bandiera. Dopo aver aperto il progetto almeno una volta:

```
godot --headless --fixed-fps 60 --script res://prove/prova_gioco.gd
```

## Versione web

```
mkdir -p esportato/web
godot --headless --export-release Web esportato/web/index.html
python3 -m http.server -d esportato/web
```

Poi apri http://localhost:8000. Su GitHub, a ogni modifica di `main`, la CI prova il gioco, lo esporta e lo pubblica su GitHub Pages.
