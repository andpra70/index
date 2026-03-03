# Indice Applicazioni Statico

Sito web statico servito da `nginx` che mostra un indice di applicazioni leggendo i dati da `config.json`.

## Struttura

- `web/index.html`: struttura della pagina
- `web/styles.css`: stile dell'interfaccia
- `web/app.js`: caricamento e rendering di `config.json`
- `web/config.json`: elenco applicazioni
- `nginx.conf`: configurazione del web server
- `Dockerfile`: immagine runtime `nginx`
- `docker-compose.yml`: avvio rapido locale

## Formato `config.json`

```json
{
  "apps": [
    {
      "name": "Nome applicazione",
      "url": "http://{{HOST}}:{{PORT}}63",
      "description": "Descrizione breve"
    }
  ]
}
```

Il placeholder `{{HOST}}` viene sostituito nel browser con l'host corrente della pagina.
Il placeholder `{{PORT}}NN` usa la porta corrente come base, azzera le ultime due cifre e somma `NN`.
Esempio: se la pagina corrente e` `http://host:50001`, `{{PORT}}63` diventa `50063`.

## Avvio

### Con Docker Compose

```bash
docker compose up --build
```

Sito disponibile su `http://localhost:6999`.

Lo script [`go.sh`](/home/andrea/devel/progetti/miei/ai/opencode/index/go.sh) avvia lo stack in background:

```bash
./go.sh
```

### Con Docker

```bash
docker build -t app-index .
docker run --rm -p 6999:80 app-index
```

## Aggiornare l'indice

Modifica `web/config.json` e ricarica la pagina. Il file viene richiesto senza cache per riflettere subito le modifiche.
