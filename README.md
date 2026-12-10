# Habbinho Hotel

Este repositório integra o Polaris, o Octane, o Octane-Renderer e o pack externo de assets para desenvolvimento e deploy. O `release.env` fixa a combinação testada por digest de imagem e SHA-256 do pack.

Os componentes vêm de três repositórios:

- [Polaris-Emulator](https://github.com/habbinho-hotel/Polaris-Emulator) — servidor Java, API HTTP, WebSocket e migrations;
- [Octane](https://github.com/habbinho-hotel/Octane) — cliente web;
- [Octane-Renderer](https://github.com/habbinho-hotel/Octane-Renderer) — SDK de renderização consumido pelo Octane como código-fonte;
- [gamedata](https://github.com/habbinho-hotel/gamedata) — pack externo de assets.

O stack mantém os Dockerfiles, o Compose e a configuração de runtime. Os repositórios de origem não precisam de distribuição Docker própria.

## Subir a release

Use Linux ou WSL com Docker Compose 2.24.4 ou superior, Make, curl, OpenSSL, Python 3 e as ferramentas GNU `flock` e `sha256sum`. Rode os comandos na raiz do `hotel`.

```sh
make up
make smoke
```

Abra http://localhost:8080. O script usa as imagens publicadas, cria `.env.hotel` com senhas locais e verifica o pack em `.cache/gamedata/`. Os volumes guardam o banco, as chaves do Polaris e as do Caddy. Use `make ps`, `make logs` e `make down` para operar a stack.

Para usar outra porta, crie um arquivo a partir de `.env.runtime.example`, ajuste `HTTP_BIND`, `PUBLIC_URL` e `PUBLIC_WS_URL`, gere as senhas e passe o caminho em `HOTEL_ENV_FILE`. Use `./scripts/smoke http://localhost:8081` para testar a porta alternativa.

O manifesto vem vazio até a primeira publicação revisada. Nesse intervalo, use o fluxo de fontes abaixo.

## Desenvolvimento local

`make dev` sincroniza os repositórios em `.sources/`, compila as imagens e sobe a stack.

```sh
make dev
make smoke
```

O primeiro build baixa dependências do Maven e do Yarn e pode demorar. O `make dev` clona o pack de assets em `.sources/gamedata/` e atualiza esse checkout quando ele está limpo. Para usar um pack já instalado, defina `GAMEDATA_DIR` ou mantenha o pack em `./gamedata`. Antes de subir, o script valida os arquivos obrigatórios e monta o pack em modo somente leitura no Polaris e no Octane.

Layout padrão:

```text
hotel/
├── .sources/
│   ├── Polaris-Emulator/
│   ├── Octane/
│   ├── Octane-Renderer/
│   └── gamedata/
└── docker/
    ├── octane/
    └── polaris/
```

O Git do hotel ignora todo o diretório `.sources/`.

Comandos úteis:

```sh
make sources  # sincroniza os repositórios, incluindo gamedata
make pull     # executa a mesma sincronização sem compilar
make build    # compila as duas imagens sem subir
make watch    # recompila e recria os serviços ao alterar fontes
make assets   # imprime o diretório de gamedata efetivo
HOTEL_MODE=local make logs
HOTEL_MODE=local make ps
HOTEL_MODE=local make down
```

Para usar checkouts existentes em vez de clonar, exporte os caminhos absolutos:

```sh
export POLARIS_SOURCE_DIR="$HOME/src/Polaris-Emulator"
export OCTANE_SOURCE_DIR="$HOME/src/Octane"
export OCTANE_RENDERER_SOURCE_DIR="$HOME/src/Octane-Renderer"
export GAMEDATA_DIR="$HOME/src/gamedata"
make dev
```

`SOURCES_DIR` muda o diretório dos clones e do pack local. Em modo local, `./scripts/dev up` e `./scripts/dev build` clonam os repositórios ausentes e atualizam os clones limpos. Por padrão, Polaris, Octane e gamedata usam a branch `dev`; o Octane-Renderer usa `main`, pois não há branch `dev` publicada nesse repositório. O script preserva checkouts com alterações locais e os caminhos explícitos informados acima. Para escolher outra branch, tag ou SHA no modo local, exporte `POLARIS_REF`, `OCTANE_REF`, `OCTANE_RENDERER_REF` ou `GAMEDATA_REF`. `make sources` continua usando as referências definidas em `sources.env`.

Use `GAMEDATA_REPO` para trocar o repositório de origem do pack. O pack é necessário para subir a stack local. O build das imagens usa apenas os três repositórios de código.

O Octane resolve o Renderer em um diretório irmão chamado `Octane-Renderer`; os checkouts em `.sources` já ficam nesse layout e os Dockerfiles preservam a composição. O Vite no host é opcional. Com a stack de `make dev` no ar, copie os exemplos de `public/configuration/` como o instalador do Octane faz e aponte `asset.url`, `gamedata.url` e `image.library.url` para o edge (`http://localhost:8080/gamedata` e `http://localhost:8080/gamedata/c_images/`). Use `AUTH_PROXY_TARGET=http://127.0.0.1:8080` e `ws://localhost:8080/ws`; o README do Octane descreve o instalador, o restante do fluxo e os requisitos de Node 22.12+ e Yarn 4.

A API, o WebSocket e `/profile-images/*` chegam ao Polaris pelo Caddy. O Java usa JDK 25 e o Maven Wrapper; consulte o README do Polaris para testes e harness de integração.

A configuração do Octane é gerada no start do container a partir dos exemplos versionados. O layout atual é `configuration/config.jsonc` mais `configuration/config/{server,hotel,features,data}.jsonc` e `configuration/client-mode.json`. Arquivos montados por volume não são sobrescritos.

O Octane inicia em português do Brasil. Os textos da interface vêm de `UITexts_br.jsonc.example`. O pack `gamedata` fornece `ExternalTexts_br.json`, `FurnitureData_br.json` e `ProductData_br.json` nas pastas de tradução em `config/`. Os nomes e descrições são combinados com o pack pelos identificadores existentes. O Polaris aplica uma migração que traduz mensagens padrão e preserva textos personalizados.

### Nomes internos do Compose

Os nomes dos serviços foram mantidos para compatibilidade com os comandos e volumes existentes:

| Serviço | Imagem | Papel |
| --- | --- | --- |
| `emulator` | `POLARIS_IMAGE` | Polaris em `:2096` (API e WebSocket) |
| `client` | `OCTANE_IMAGE` | Octane servido por nginx na porta 80 |
| `edge` | Caddy | publica `HTTP_BIND` e encaminha `/ws`, `/api/*`, `/profile-images/*` e `/nitro-sec/*` ao Polaris |

## Metadados das imagens

As imagens são publicadas por `.github/workflows/images.yml` quando o repositório do hotel recebe uma tag `image-v*`. O workflow exige SHAs de 40 caracteres em `sources.env`, clona essas revisões em `.sources/`, compila `linux/amd64` e `linux/arm64` e publica:

- `ghcr.io/habbinho-hotel/octane:image-vX.Y.Z` e `:sha-<commit-do-hotel>`;
- `ghcr.io/habbinho-hotel/polaris-emulator:image-vX.Y.Z` e `:sha-<commit-do-hotel>`.

O resumo do job imprime os digests multiarch e um bloco pronto para colar no `release.env`. As imagens carregam as labels OCI:

| Label | Imagem Polaris | Imagem Octane |
| --- | --- | --- |
| `org.opencontainers.image.source` | repositório Polaris-Emulator | repositório Octane |
| `org.opencontainers.image.revision` | commit do Polaris | commit do Octane |
| `org.opencontainers.image.version` | tag `image-v*` | tag `image-v*` |
| `org.opencontainers.image.licenses` | GPL-3.0-only | GPL-3.0-only |
| `io.habbinho.octane.renderer.source` / `.revision` | — | repositório e commit do Octane-Renderer |
| `io.habbinho.stack.source` / `.revision` | repositório e commit do hotel | repositório e commit do hotel |

O `release.env` registra os mesmos SHAs em `POLARIS_REVISION`, `OCTANE_REVISION` e `OCTANE_RENDERER_REVISION`, além das imagens por digest e do pack. Um manifesto preenchido fica assim (valores ilustrativos):

```dotenv
OCTANE_IMAGE=ghcr.io/habbinho-hotel/octane:image-v1.2.3@sha256:...
POLARIS_IMAGE=ghcr.io/habbinho-hotel/polaris-emulator:image-v1.2.3@sha256:...
GAMEDATA_VERSION=2026-12-09
GAMEDATA_URL=https://github.com/habbinho-hotel/gamedata/releases/download/2026-12-09/gamedata.tar.gz
GAMEDATA_SHA256=...
OCTANE_REVISION=<sha do Octane>
OCTANE_RENDERER_REVISION=<sha do Octane-Renderer>
POLARIS_REVISION=<sha do Polaris>
```

Para inspecionar uma imagem local:

```sh
docker image inspect habbinho/octane:local --format '{{json .Config.Labels}}'
docker image inspect habbinho/polaris:local --format '{{json .Config.Labels}}'
```

## Promover uma combinação

1. Fixe as revisões em `sources.env` como SHAs de 40 caracteres e confirme a CI dos componentes. Marque o commit do hotel com uma tag `image-vX.Y.Z`; o workflow de imagens publica os dois pacotes e mostra os digests no resumo do job.
2. Prepare o pack a partir de um diretório de staging revisado. Publique `gamedata.tar.gz` numa Release imutável, com o SHA-256. O pacote precisa ser autorizado para uso e redistribuição. O snapshot histórico requer auditoria antes de qualquer publicação nova. [Empacotador do gamedata](https://github.com/habbinho-hotel/gamedata)
3. Abra um PR atualizando `release.env` com `ghcr.io/habbinho-hotel/octane:image-vX.Y.Z@sha256:…`, `ghcr.io/habbinho-hotel/polaris-emulator:image-vX.Y.Z@sha256:…`, as três revisões de origem e uma versão nova de gamedata a cada alteração de bytes.
4. Rode o smoke e confira no navegador cadastro ou login, entrada em quarto, avatar, inventário e requests de assets. Valide migrations em banco vazio e numa cópia do banco anterior. Use como referências os contratos em `Polaris-Emulator/protocol/`, `client.release.allowed` no banco e a configuração do Octane. Marque o commit do stack com uma tag depois da validação. Com o manifesto preenchido, a CI do stack cobre API, configuração, assets e handshake WS.

Mantenha o release anterior disponível para rollback. Configure revalidação de cache em `/gamedata/` e troque para URLs versionadas antes de habilitar cache imutável.

As revisões, os testes e a ordem de recuperação da integração de 5 de dezembro de 2026 estão no [registro histórico](docs/integracao-2026-12-05.md). Os nomes de repositório e imagem mudaram depois daquele registro; vale o fluxo descrito neste README.

## Deploy do MVP

Use uma VM Linux com disco persistente, Docker e DNS do domínio apontado para o host. A primeira opção é uma OCI Ampere A1, se houver capacidade na região e as imagens tiverem sido testadas em ARM. Um VPS pode usar o mesmo Compose. Mantenha a instância ligada para evitar depender de um mecanismo separado de despertar sob demanda.

Crie `/etc/habbinho/prod.env` com permissão `0600`. Defina `DB_PASSWORD` e `DB_ROOT_PASSWORD` com senhas fortes exclusivas e ajuste o domínio e as URLs.

```dotenv
HOTEL_SITE=hotel.exemplo
PUBLIC_URL=https://hotel.exemplo
PUBLIC_WS_URL=wss://hotel.exemplo/ws
```

Fixe também `MARIADB_IMAGE` e `CADDY_IMAGE` por digest nesse arquivo. Configure portas 80 e 443 para o Caddy, que obtém e renova TLS. O Octane e o Polaris compartilham a mesma origem via `/api` e `/ws`. Banco e Polaris ficam na rede do Compose.

O modo de produção usa as imagens por digest e o pack de assets do manifesto `release.env`. Na primeira subida, prepare os serviços internos antes de expor o Caddy.

```sh
export HOTEL_MODE=prod HOTEL_ENV_FILE=/etc/habbinho/prod.env
./scripts/dev up db emulator client
./scripts/dev compose exec db mariadb -u polaris -p habbo
```

No MariaDB, configure a origem autorizada com o hostname real, sem esquema ou porta. Cadastre o IP interno fixo do Caddy para o Polaris conseguir distinguir jogadores atrás do proxy.

```sql
INSERT INTO emulator_settings (`key`, `value`) VALUES
  ('ws.whitelist', 'hotel.exemplo'),
  ('ws.ip.header', 'X-Forwarded-For'),
  ('ws.ip.header.trusted', '172.30.89.2')
ON DUPLICATE KEY UPDATE `value` = VALUES(`value`);
```

Se a sub-rede se sobrepuser a uma rede da VM, ajuste `HOTEL_SUBNET`, `HOTEL_DYNAMIC_RANGE` e `HOTEL_PROXY_IP` no `prod.env` antes da primeira subida. Reserve o IP do Caddy fora da faixa dinâmica do Compose e use o IP escolhido no SQL. Reinicie o Polaris, suba o edge e rode o smoke.

```sh
./scripts/dev compose restart emulator
make up
./scripts/smoke https://hotel.exemplo
```

Inclua os volumes `db-data` e `polaris-data` no disco persistente. Após parada da JVM, os sockets, as sessões em RAM e gravações pendentes se perdem. O banco e as chaves sobrevivem enquanto os volumes existirem. Habilite fotos e emblemas gerados só após provisionar armazenamento gravável específico e incluí-lo no backup.

### Backup e recuperação

Rode `make backup` no modo do ambiente desejado (`HOTEL_MODE=local make backup` ou `HOTEL_MODE=prod HOTEL_ENV_FILE=... make backup`). Ele gera um dump consistente, com lock das tabelas para cobrir MyISAM, em `.backups/`. Antes de migrations em produção, pare o Polaris e quaisquer outros escritores. Proteja o `prod.env` e faça uma cópia criptografada de `/data` do Polaris, que contém as chaves usadas pela instalação. Guarde os backups fora da VM.

Ensaie o restore num projeto Compose separado. Selecione o projeto de destino em `HOTEL_PROJECT_NAME` e confirme que seu banco `habbo` está vazio. Recupere as chaves no volume de destino com dono UID/GID 1000 e permissão `0600` para `secrets.env` antes de iniciar o Polaris.

```sh
./scripts/dev up db
./scripts/dev compose exec -T db sh -c 'MYSQL_PWD="$MARIADB_ROOT_PASSWORD" exec mariadb -uroot "$MARIADB_DATABASE"' < /caminho/do/backup.sql
```

Se o schema continua compatível após um deploy, reaplique a tag anterior. Para migration incompatível, recupere o backup pré-deploy num banco limpo, com a release correspondente. Gravações posteriores ao backup precisam de tratamento separado.

Guarde o token de acesso a imagens privadas no host com permissão de leitura do pacote. O CI publica com `GITHUB_TOKEN`. Revogue o token HabboAssets que já foi rastreado no client e rotacione credenciais de banco reutilizadas. Para banco existente, altere a senha no próprio MariaDB e no arquivo de ambiente.
