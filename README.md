# E-Reader — port z SCP: CB – Ultimate Edition Reborn

Mod oparty na `ExampleMod.zip`. Dodaje przedmiot **E-Reader** (oraz warianty **E-Reader 20** i **E-Reader Ultimate**) z SCP: CB – Ultimate Edition Reborn.

## Co jest w środku

| Plik | Rola |
| --- | --- |
| `Data/items.ini` | definicje trzech przedmiotów (nazwa, model, ikona, skala, dźwięk) |
| `GFX/Items/e_reader.b3d` | model 3D czytnika |
| `GFX/Items/e_reader.png` | tekstura modelu |
| `GFX/Items/Inventory Icons/INV_e_reader.png` | ikona w ekwipunku |
| `GFX/Items/HUD Textures/e_reader_on.png`, `e_reader_off.png` | ekrany HUD (włączony / wyłączony) |

Parametry pochodzą wprost z kodu Ultimate Edition Reborn (`Source Code/Loading_Core.bb`):

```text
CreateItemTemplate(..., "E-Reader", it_e_reader, "e_reader.b3d", "INV_e_reader.png", "", 0.0012, ITEM_SOUND_PLASTIC)
CreateItemTemplate(..., "E-Reader 20", it_e_reader20, "e_reader.b3d", "INV_e_reader.png", "", 0.0012, ITEM_SOUND_PLASTIC)
CreateItemTemplate(..., "E-Reader Ultimate", it_e_readerulti, "e_reader.b3d", "INV_e_reader.png", "", 0.0012, ITEM_SOUND_PLASTIC)
```

## Ważne: zachowanie przedmiotu

Plik `items.ini` opisuje tylko wygląd i podstawowe parametry przedmiotu. Cała mechanika E-Readera w Ultimate Edition Reborn jest zaszyta w kodzie źródłowym (Blitz3D):

- skanowanie i przechowywanie stron `Paper` (`Items_Core.bb`),
- przewijanie stron klawiszami **1** (w lewo), **2** (w prawo), **3** (strona główna) (`Main_Core.bb`),
- baterie: zwykły E-Reader przyjmuje 4.5 V, 9 V i 999 V (~285,7 s pracy), E-Reader 20 tylko 18 V (~2857 s), E-Reader Ultimate nie wymaga baterii,
- warianty tworzone w SCP-914 (Fine → E-Reader 20, Very Fine → E-Reader Ultimate).

Żeby przedmiot **działał**, a nie tylko się wyświetlał, trzeba przenieść odpowiednie fragmenty kodu z `Items_Core.bb`, `Main_Core.bb`, `Save_Core.bb`, `Event_Scripts_Core.bb` i `Loading_Core.bb` (stałe `it_e_reader`, `it_e_reader20`, `it_e_readerulti` oraz pola `EReaderPage`, `EReaderPageAmount`) do kodu gry, w której mod ma działać. W samym formacie `items.ini` nie da się tego zapisać.


## Skryptowanie (`main.as`)

Wersja Steam 1.3.12.x nie ma własnych skryptów w modach, ale SCP: CB Community Preservation Project udostępnia **API skryptowe w AngelScript** (early access): [dokumentacja hooków](https://github.com/SCP-CB-CPP/Documentation/blob/main/Articles/Hooks.md).

Plik `main.as` w tym folderze to szkic mechaniki E-Readera napisany pod to API:

| Funkcja | Rola |
| --- | --- |
| `Hook_UpdateItem` | stan czytnika dla każdego przedmiotu |
| `Hook_SelectItem` | otwarcie czytnika po wybraniu z ekwipunku |
| `Hook_CombineItems` | skanowanie `Paper` (E-Reader + papier) |
| `Hook_Use914` | SCP-914: Fine → E-Reader 20, Very Fine → E-Reader Ultimate |
| `Hook_Update` | sterowanie: **kółko myszy** = przewijanie, **PPM** = strona główna, klawisze 1/2/3 jako alternatywa |
| `Hook_DrawHUD` | wyświetlanie tytułu, numeru strony i treści |

Skrypt nie był kompilowany (brak dostępu do builda z API); wymaga włączenia early access API po stronie gry oraz ewentualnych korekt nazw pól.

## Licencja

Model, tekstury i ikona pochodzą z repozytorium [Team-X3D/scpcb-uer](https://github.com/Team-X3D/scpcb-uer) (tag `v2.2_Beta`) i są objęte licencją **CC BY-SA 3.0**. Źródło dopisane w `Credits.txt`.
