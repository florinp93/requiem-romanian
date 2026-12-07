# A Plague Tale: Requiem — Romanian translation
<img width="1672" height="941" alt="A Plague Tale_ Requiem – Traducere Română" src="https://github.com/user-attachments/assets/242fee69-1c1e-42e3-8a56-6c2864b59df8" />

**Traducere neoficială în limba română, realizată de zerkiller93 (Zerk Mods).**

[Descarcă / Download](https://github.com/florinp93/requiem-romanian/releases/latest) · [Raportează o problemă / Report an issue](https://github.com/florinp93/requiem-romanian/issues) 

## Română

Traducerea acoperă dialogurile și subtitrările, replicile din timpul jocului, meniurile, setările, obiectivele, tutorialele, Codexul, ecranele de încărcare și creditele. Vocile rămân neschimbate.

Fonturile sunt adaptate pentru **ă Ă ș Ș ț Ț**, cu virgulă dedesubt pentru ș și ț. Pachetul distribuie diferențele pentru fonturi, nu fișierele originale complete.

### Instalare

1. Descarcă `Requiem-RO-1.0.0.zip` din [Releases](https://github.com/florinp93/requiem-romanian/releases/latest) și dezarhivează-l.
2. Rulează `install.bat`. Dacă folderul jocului nu este găsit automat, selectează folderul care conține `APlagueTaleRequiem_x64.exe`.
3. În joc, selectează **English** pentru text și subtitrări. Textul românesc înlocuiește textul englezesc.

Instalatorul folosește PowerShell din Windows; Python nu este necesar. Verifică prin SHA-256 fișierele jocului înainte de modificare și rezultatele după aplicare. Dacă versiunea fișierelor nu corespunde, instalarea se oprește. Păstrează folderul `RO_mod_backup` creat în folderul jocului.

### Compatibilitate și dezinstalare

- Versiunea 1.0.0 a fost publicată pe Zerk Mods la **5 decembrie 2026**. Conform paginii originale, a fost testată cap-coadă pe versiunea Steam din noiembrie 2026.
- Versiunile GOG, Epic și Game Pass nu au fost testate. Compatibilitatea este verificată după hash-urile fișierelor din `manifest.json`.
- Pentru dezinstalare, rulează `uninstall.bat`; sunt restaurate fișierele originale din copia de siguranță. Alternativ, folosește verificarea integrității fișierelor din Steam.
- O actualizare a jocului poate restaura fișierele originale. Reinstalează modul numai dacă hash-urile versiunii sunt compatibile.

### Limitări cunoscute

- Textul englezesc nu este disponibil cât timp modul este instalat.
- Unele caractere central-europene, precum Ż, Ę, Ď și ś, au fost redesenate pentru literele românești. Textul polonez și ceh poate afișa aceste caractere incorect cât timp modul este instalat.

Pentru greșeli de traducere sau text tăiat, deschide un [issue](https://github.com/florinp93/requiem-romanian/issues). Include textul actual, corectura propusă, capitolul și, dacă este posibil, o captură de ecran. Pentru probleme de instalare, include magazinul, versiunea jocului și mesajul de eroare.

## English

An unofficial Romanian text localization by **zerkiller93 / Zerk Mods**, covering dialogue, subtitles, in-game barks, menus, settings, objectives, tutorials, Codex, loading screens and credits. Voice audio is unchanged. Font patches add Romanian diacritics in the style of the original fonts.

### Install and remove

1. Download and extract `Requiem-RO-1.0.0.zip` from [Releases](https://github.com/florinp93/requiem-romanian/releases/latest).
2. Run `install.bat`; select the folder containing `APlagueTaleRequiem_x64.exe` if prompted.
3. Set the game's text/subtitle language to **English**. Romanian replaces English text.

Run `uninstall.bat` to restore backups, or use Steam's file integrity verification. Keep the `RO_mod_backup` folder. Windows PowerShell is used; Python is not required.

The original publication reports a full playthrough on the November 2026 Steam build. Other storefronts are untested. The installer checks game file hashes before changes and verifies patched results. A game update or another mod may make the files incompatible.

English text is unavailable while installed. Some Polish and Czech glyphs are repurposed for Romanian characters and will display incorrectly in those languages until the mod is removed.

### Repository and release contents

| File | Purpose |
| --- | --- |
| `files/tt01.pc` | Replacement localized text resource |
| `files/*.DPC.patch` | Byte patches for font resources |
| `manifest.json` | Expected original and modified file hashes |
| `mod.ps1` | Installation, backup, verification and restoration logic |
| `install.bat`, `uninstall.bat` | Windows entry points |
| `README.txt` | Original bilingual instructions, with author and issue links completed in this repository |

The v1.0.0 release archive is the original published download, preserved byte-for-byte. Its bundled README still has placeholder author/report links; use this repository's credits and Issues page. No gameplay or installer changes were made for this migration.

**Original archive SHA-256:**

```text
98eec2f358174a42ccb711e08c04e34e2944ccfedeba2f626a7d113db6935d32
```

## Credits

Translation and review: **zerkiller93 (Zerk Mods)** — [florinp93](https://github.com/florinp93).

A Plague Tale: Requiem © Asobo Studio / Focus Entertainment. This is an unofficial fan translation and is not affiliated with or endorsed by the game's developers or publisher. A separately obtained compatible copy of the game is required. No license to the original game or its assets is granted by this repository.
