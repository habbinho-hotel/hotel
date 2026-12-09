# Integração Polaris e Octane de 5 de dezembro de 2026

> Registro histórico da integração. Os componentes agora vêm de `Polaris-Emulator`, `Octane` e `Octane-Renderer`, e as imagens usam `ghcr.io/habbinho-hotel/polaris-emulator` e `ghcr.io/habbinho-hotel/octane`. Consulte o [README](../README.md) para o fluxo e os nomes atuais.

## Revisões e bases

| Componente | Referência Habbinho de partida | Base comum | `main` do upstream |
| --- | --- | --- | --- |
| Polaris | `bdb10e932b90abec3f81472edd9a2b7868f99248` | `9d9d7533c10a7cb4fedc261f222e820aa312c9ce` | `b4cb86fc2e992fc75947c19ec62616aa44a6486a` |
| Octane | `64f6c0c8c` (`dev`) | `50496730d6bb45f8cdd9260281c361fb242785e4` | `d3945d4472c7537314b0c518eebb984e612d5d73` |
| Octane-Renderer | `64f6c0c8c` (`dev`) | `f4024aa2e69a53e8d764b85c952df805ff90b575` | `e3f0951b181af53473382b560cd819eaa8cfd1f9` |
| Stack | `5d191b9b9085a0b6e64757af5d21c8f641f26797` | `89c9ddf2e79797e3af732d5ed0ada65387be58a7` | `89c9ddf2e79797e3af732d5ed0ada65387be58a7` (`origin/main`) |
| Gamedata | `18bae07886d48bdcbf42f3fda38786b401e446c1` | `18bae07886d48bdcbf42f3fda38786b401e446c1` | `18bae07886d48bdcbf42f3fda38786b401e446c1` (`origin/main`) |

O Polaris tinha oito commits locais e 121 de upstream após a base em comum. O fork carrega o cadastro com SSO, a distribuição Docker e uma alteração nas mensagens do bônus. O script antigo combina uma base anterior ao namespace `polaris` com `origin/dev`. A integração usou o histórico com o namespace atual. O primeiro commit isolou reversão e importação assíncrona do Furnidata, seguido de merges por grupos da linha principal do upstream.

O cliente parte de `dev`, um commit à frente de `main`, para herdar o retry do bônus. Os imports originais dos subtrees apontam para `7ce36376f` e `8a1f4848e`. Os dois pulls preservam a geração de configuração do Docker, o pack externo do Vite e a reprodução repetida de móveis de som. A configuração nova usa `configuration/config.jsonc` e `configuration/config/server.jsonc`. A configuração de instalações anteriores continua disponível no fluxo de compatibilidade do cliente.

O stack parte do commit local que valida e prepara os bundles essenciais. O Caddy encaminha `/profile-images/*` e os dois endpoints do modo seguro do Nitro ao Polaris. O Vite encaminha essas rotas no desenvolvimento. O container grava as imagens de perfil em `/data/profile-images` por padrão. O smoke reconhece os formatos original e atual de configuração, verifica os scripts de bootstrap e confirma que o Polaris responde à rota de opções de perfil.

Os 65.119 assets do checkout de `gamedata` têm os mesmos modos e blobs do pack do cliente de partida. O pack versionado cobre os bundles de roupa e sons usados na validação. A procedência e a etapa de revisão para redistribuição constam em `PROVENANCE.md` e no README do pack. A validação monta o checkout em modo somente leitura nos dois containers.

## Combinações validadas

| Ambiente | Servidor | Cliente e dados |
| --- | --- | --- |
| Compose descartável | Polaris 4.2.139 com o commit de migração `e2130eeac` | Cliente `a1f3b1b17` e pack `18bae078` |
| Fixture E2E descartável | Polaris 4.2.139 | Octane-Renderer de `30e33b00c` e dados sintéticos da fixture |
| Migrações MariaDB 11.4.14 | Polaris 4.2.139 | Schema vazio e snapshots sintéticos das versões `2dc5f249b` e `bdb10e932`, com restauração pré-migração |

As branches de revisão são `feature/polaris-upstream-20261205` (`29695af43`), `integration/upstream-2026-12-05` (`30e33b00c`) e `integration/polaris-octane-2026-12-05`. Os últimos commits após as imagens candidatas alteram testes e suas fixtures.

Os snapshots tinham 227 entradas Flyway. Cada upgrade chegou a 249, preservou os dados representativos e os checksums registrados, e o restore retornou às 227 entradas. A migração de Hotel View resolve o script original pelo histórico aplicado. Os checksums publicados são `-105680338` e `1985529656`. Uma migração posterior atualiza o texto intacto do bônus de 120 para 100. O teste cobre a preservação de texto editado pelo operador.

No Compose, o smoke confirmou os scripts de bootstrap, as URLs de API e WebSocket, os bundles e o upgrade HTTP 101. Nove arquivos do pack foram comparados byte a byte. O Playwright MCP confirmou cadastro com ticket SSO, login, entrada em quarto, inventário e envio, listagem e leitura de um banner de perfil. O Vite encaminhou API e perfil e serviu o FigureData do pack externo. A fixture do Renderer cobriu login e reconexão, inventário com confirmação no banco, Messenger e compra da roupa `clothing_gatsby` para liberar o conjunto `3322`. O teste verificou o resgate após colocação no quarto e o modo de desbloqueio imediato. Neste último, o banco confirmou a cobrança de seis créditos, a concessão da roupa e a ausência do móvel comprado.

Polaris e Renderer classificaram 998 pacotes verificados e 369 exceções no contrato compartilhado. Para roupas, foram conferidos registros, identificadores e campos de `3492` (compra), `869` (confirmação), `3374` (resgate) e `1450` (guarda-roupa). Combinações Web com apenas um dos componentes atualizado ficaram fora da validação.

O pacote `3492` envia página e oferta como inteiros, dados opcionais como string e quantidade como inteiro. O `3374` envia o ID inteiro do móvel colocado. O `1450` envia listas com contagem de IDs de conjuntos e de nomes vinculados, seguidas pelo mapa opcional de nomes e IDs. No perfil `3898`, o Renderer lê a extensão na mesma ordem do servidor, com três IDs inteiros, os nomes das duas imagens e o estilo em strings, a máscara de recursos e os três inteiros da pose.

O pack legado continua sem as texturas opcionais de Habbo Stories, o ícone da moeda 105 e o manifesto SoundData do soundboard. Os pads com URL própria e o áudio do móvel testado foram servidos pelo stack. As ausências já aparecem com a configuração do cliente de partida.

## Verificações locais

- Polaris passou em `verify` com cobertura no JDK 25 e em `package` no JDK 26. Cada execução teve 5.682 casos unitários, 12 ignorados e zero falhas. `verify` também passou em 92 casos de integração, com zero omitidos. Spotless, SpotBugs e os testes de ABI dos plugins passaram.
- `MigrationRunnerIT` passou com 19 casos em cada versão MariaDB testada (10.11.14, 11.4.12, 11.4.14 e 12.3). `MariaDbMigrationBackupIntegrationTest` também passou com restauração real.
- Renderer passou em `compile:fast` e em 1.527 testes. A regressão adicional de repetição de áudio também passou, assim como os quatro cenários E2E da fixture.
- Octane passou em `typecheck` e `build`. Na suíte completa, 5.292 casos passaram, cinco foram ignorados e um teste de interface atingiu o timeout. Os seis casos desse arquivo passaram na execução isolada.
- No stack passaram ShellCheck, o dry-run do Makefile, os três manifests do Compose, a validação do Caddy e o smoke com as imagens locais. O banner voltou a ser servido após recriar o projeto com o mesmo volume.
- O pack passou em `check-gamedata` e nos oito arquivos do validador de configuração. O empacotador produziu arquivos idênticos em duas execuções da fixture e recusou symlinks.

## Ordem de promoção

1. Revise os commits em cada repositório e confirme a combinação completa em ambiente descartável. Vincule os SHAs dos componentes e o SHA-256 do pack à evidência da validação.
2. Prepare ou reutilize o pack autorizado. Empacote a partir da árvore aprovada, confira o SHA-256 da saída e a integridade dos assets. Preserve a versão existente quando usar os mesmos bytes e use uma versão nova quando eles mudarem. A autorização para uso local e a auditoria para redistribuição têm registros próprios no repositório do pack.
3. Publique as imagens do Polaris e do cliente a partir das revisões revisadas, seguindo os workflows por tag `image-v*`. Registre os digests multiarch e confirme a disponibilidade do pack antes de propor a atualização de `release.env`.
4. Promova o manifesto como uma combinação de Polaris, cliente e pack. Pare as escritas antes da migração, salve o banco e o `/data` do Polaris, execute a migração e valide a prontidão da API. Libere o tráfego da combinação após smoke, incluindo o `client.release.allowed` aplicável, bootstrap, assets, login e WebSocket.

## Recuperação da versão anterior

Guarde o `release.env` anterior, os digests das imagens, a versão e o hash do pack, o snapshot de `polaris-data` e um dump pré-migração do banco. O volume `polaris-data` inclui as chaves de sessão, arquivos gerados e uploads de perfil. Use `HOTEL_MODE` e `HOTEL_ENV_FILE` do ambiente e siga o [procedimento de backup e restore](../README.md#backup-e-recuperação). Suspenda o tráfego, pare o Polaris e qualquer outro escritor antes do dump consistente que cobre as tabelas MyISAM.

Se precisar recuperar a combinação, ensaie em projeto Compose separado. Valide o dump e restaure-o em um schema limpo, usando a versão do MariaDB da origem. Restaure `polaris-data` na mesma revisão do backup com UID/GID `1000` e permissão `0600` para `secrets.env`, selecione o manifesto anterior e suba os serviços internos. Confira a API, o bootstrap, os bundles e o WebSocket antes de restabelecer o tráfego. Preserve separadamente o dump da versão mais recente para reconciliar gravações posteriores ao backup. Só reutilize o banco pós-migração com as imagens anteriores após confirmar a compatibilidade do schema com o Polaris anterior.
