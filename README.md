# Snake con Swipe
**Autore:** Jacopo Rigo

## Descrizione del progetto
**Snake con Swipe** e' un'applicazione Flutter che implementa il classico gioco Snake su griglia.
Il progetto utilizza un **game loop basato su Timer periodico** e un controllo tramite **GestureDetector** per gestire gli swipe.

### Funzionalita' principali
- Movimento del serpente tramite swipe orizzontali e verticali
- Aggiornamento continuo della posizione con tick temporizzati
- Generazione casuale del cibo in celle libere
- Crescita del serpente quando mangia il cibo
- Rilevamento collisioni con muri e corpo (Game Over)
- Contatore punti e pulsante di riavvio partita

## Controlli dell'app
- **Swipe a destra/sinistra:** Muove il serpente in orizzontale
- **Swipe in alto/basso:** Muove il serpente in verticale
- **Pulsante "Ricomincia":** Resetta stato, punteggio e riparte con una nuova partita

---

## Scelte di sviluppo e motivazioni
**Game loop con Timer.periodic:**  
un timer con intervallo fisso (`tickRate`) aggiorna lo stato del gioco a ogni tick. Questa soluzione e' semplice, leggibile e adatta a una logica a turni discreti su griglia.

**Gestione input con GestureDetector:**  
la direzione viene ricavata dalla velocita' finale dello swipe (`DragEndDetails`). L'input non cambia subito la posizione: aggiorna la direzione per il tick successivo, mantenendo il movimento coerente.

**Gestione dello stato con StatefulWidget:**  
variabili come `_snake`, `_food`, `_direction`, `_queuedDirection`, `_score` e `_isGameOver` descrivono completamente lo stato della partita. Al Game Over il timer viene fermato e al restart viene ricreato lo stato iniziale.

**Struttura del codice:**  
la logica e' separata in metodi dedicati (`_startLoop`, `_tick`, `_generateFood`, `_onSwipe`, `_resetGame`) per migliorare chiarezza e facilita' di spiegazione/manutenzione.

---

## Note tecniche
### Griglia di gioco
La board e' una griglia logica `20 x 20`, renderizzata con `GridView.builder`.

### Regole di movimento
Non e' consentita l'inversione immediata di direzione (180 gradi) per evitare auto-collisioni istantanee.

### Gestione memoria e ciclo di vita
Il `Timer` viene annullato in `dispose()` per evitare leak di risorse quando la pagina viene chiusa.
