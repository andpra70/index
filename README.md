# Indice Applicazioni Statico

Sito web statico servito da `nginx` che mostra un indice di applicazioni leggendo i dati da `config.json`.

## Struttura

- `web/index.html`: struttura della pagina
- `web/styles.css`: stile dell'interfaccia
- `web/app.js`: caricamento e rendering di `config.json`
- `web/config.json`: elenco applicazioni
- `nginx.conf`: configurazione del web server
- `Dockerfile`: immagine runtime `nginx`
- `docker-compose.yml`: stack produzione basato su immagini pubblicate

## Formato `config.json`

```json
{
  "apps": [
    {
      "name": "Nome applicazione",
      "url": "./catalogo-opere/",
      "description": "Descrizione breve"
    }
  ]
}
```

`url` puo` essere relativa o assoluta:

- un valore relativo come `./catalogo-opere/` viene risolto rispetto alla directory da cui la pagina corrente e` servita, quindi l'indice puo` essere spostato sotto qualunque path senza dover cambiare il frontend;
- i placeholder legacy `{{HOST}}` e `{{PORT}}NN` restano supportati per deployment basati su porte.

## Avvio

### Con Docker Compose

Il file `docker-compose.yml` usa immagini pubblicate su Docker Registry ed espone:

- `app-index` su `6999`
- `galleria` su `6960`
- `minicms` su `6961`
- `watermark` su `6962`
- `catalogo-opere` su `6963`
- `crawler` su `6964`
- `calendario` su `6965`

Se usi un reverse proxy e pubblichi tutto sotto uno stesso prefisso, puoi lasciare `web/config.json` con URL relativi come `./galleria/`, `./minicms/`, ecc. In questo caso l'indice segue automaticamente il contesto della pagina corrente.

Se invece esponi ogni applicazione su una porta diversa, puoi ancora usare i placeholder legacy `{{HOST}}` e `{{PORT}}NN`.

```bash
docker compose pull
docker compose up -d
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

### Deploy su Docker Registry

Copia `.env.example` in `.env` e imposta almeno `DOCKER_IMAGE`.

```bash
cp .env.example .env
./deploy.sh
```

Lo script costruisce l'immagine con `Dockerfile` locale e pubblica `${DOCKER_IMAGE}:${DOCKER_IMAGE_TAG}`.

### Run da Docker Registry

Dopo aver configurato `.env`:

```bash
./run.sh
```

Lo script esegue `docker pull`, sostituisce un eventuale container con lo stesso nome e avvia il servizio su `${HOST_PORT}`.

Se vuoi una versione senza `.env`, usa `./run0.sh`, che contiene i parametri Docker espliciti nello script.

## Aggiornare l'indice

Modifica `web/config.json` e ricarica la pagina. Il file viene richiesto senza cache per riflettere subito le modifiche.
