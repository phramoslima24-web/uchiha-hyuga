# Uchiha Hyuga Evolution

Addon **independente** para **NarutoTo 0.4.1** (Minecraft 1.20.1, Forge 47, Java 17). Nenhum JAR original e modificado
ou empacotado; **nenhum mod e dependencia de compilacao** (toda a integracao e feita por reflexao em tempo de execucao).

- modid: `uchiha_hyuga_evolution`
- Obrigatorio: `narutoto` >= 0.4.1
- Opcionais (integracao automatica se presentes): `rinnesharingan`, `narutoto_mangekyou`, `rinnegan_paths`, `kamuiprison`

> **AVISO:** este codigo foi escrito por analise do codigo-fonte do NarutoTo e do bytecode dos addons, mas **nao foi
> compilado nem testado em jogo** (o ambiente de desenvolvimento nao tinha rede/Gradle/javac). Veja "Verificacao".

## Funcionalidades

### Transplante de Byakugan (so cla Uchiha)
- Cla Uchiha = advancement `narutoto:uchiha_clan` concluido (a mesma fonte de verdade que o NarutoTo usa).
- Matar `narutoto:hyuga_npc` ou `narutoto:neji_npc` (mortes causadas pelo jogador, inclusive por projetil) como Uchiha
  entrega **exatamente 1** `narutoto:byakugan_eyeball` (100%). O drop de 20% do NarutoTo e removido naquela morte para
  nao duplicar. Quem nao e Uchiha continua com o comportamento original.
- Clique direito com o item reaproveita o item original, mas para Uchiha o evento e tratado antes do NarutoTo
  (que bloquearia Uchiha e falha em 80% dos casos): sucesso garantido, item consumido (servidor), flag persistente
  `uhe_data.transplanted` salva no NBT do jogador (sobrevive a relog, morte, dimensao e reinicio).
- Nao Uchiha: nada muda (fluxo original).

### Sequencia dos olhos (seta para cima)
B / seta para cima / seta para baixo do NarutoTo continuam intactos. Sequencia: Sharingan -> Mangekyou -> Rinnegan
(NarutoTo) -> Rinne-Sharingan (addon) -> **Byakugan (so se transplantado)** -> **Modo Combinado**.
Sem transplante, a seta apos o Rinne-Sharingan vai direto ao Modo Combinado.
Nenhum KeyMapping novo: usa o KeyMapping original `key.narutoto.upgrade_sharingan` e so envia pacote quando o
Rinne-Sharingan ja esta ativo (nesse caso o addon Rinne nao envia nada), evitando ativacao dupla. O servidor revalida tudo.

### Modo Combinado
- Exige Mangekyou e Rinnegan desbloqueados (advancements `learn_mangekyo_sasuke`/implante do addon Mangekyou e
  `learn_rinnegan`/Rinne-Sharingan). Byakugan nao e exigido; se transplantado, `if_byakugan` fica ligado (visao noturna,
  brilho de entidades, gasto de chakra do NarutoTo).
- Visual: um olho Rinnegan (`rinnegan2.png`) e um Mangekyou (`mangekyou_sasuke/obito` conforme `mangekyo_owner`, senao
  `two_sharingan`), cada um numa metade UV da textura de rosto inteiro. As camadas originais (NarutoTo + addons) sao
  envolvidas e deixam de desenhar no Byakugan/Combinado: nao ha sobreposicao.
- Permanece ate B; seta para cima nao altera. B desliga os olhos (o proprio NarutoTo zera `if_sharigan`) e o modo encerra.
- Estado sincronizado servidor -> cliente (`SyncPacket`); poderes sempre validados no servidor.

## Integracoes
| Addon | Como |
|---|---|
| NarutoTo | Variaveis por reflexao; advancements; `RightClickItem` (HIGHEST) e `LivingDeathEvent` (LOWEST). Eye layers envolvidas por nome de classe. |
| Rinne-Sharingan | `RinneState.isActive` / `ClientState.isActive` por reflexao. O Modo Combinado **mantem o Rinne-Sharingan ativo**, entao Troca de Corpo, Amaterasu (com a alternancia de estagio 3/4 do proprio addon) e Susanoo seguem funcionando. Sem tecla nova. |
| Rinnegan Six Paths | Exige `if_sharigan == 4`; o Modo Combinado mantem 4. Nada e alterado. |
| Mangekyou Addon | Habilidades exigem `if_sharigan >= 2`; permanecem validas. Implante detectado pela chave NBT `mkaddon_implant`. Camada `EyeLayer` apenas suprimida visualmente no combinado. |
| Kamui Prison | Exige `if_sharigan == 2`. No Modo Combinado, com um jutsu Kamui selecionado, o estagio vale 2 **somente entre o fim de um tick e o inicio do proximo** (janela dos pacotes de tecla) e e revertido antes de qualquer tick de outro mod. Melhor esforco. Fora do combinado nada muda. |

## Compilar pelo GitHub
1. Crie um repositorio e envie **todo** o conteudo desta pasta.
2. Aba **Actions** -> workflow **Build Uchiha Hyuga Evolution** (roda a cada push; ou "Run workflow").
3. O workflow usa Java 17, gera o `gradle-wrapper.jar` se estiver ausente, roda `./gradlew build` e publica
   `build/libs/*.jar` como artefato `uchiha_hyuga_evolution-jar`. Erros aparecem como anotacoes `::error::` e no fim do log.
4. Instale o JAR do artefato em `mods/` junto com NarutoTo 0.4.1 (e os addons desejados).

## Limitacoes (nao integrado com seguranca)
1. **Telescopio do Byakugan** e outras habilidades que exigem o advancement `learn_byakugan`: nao concedemos esse
   advancement porque, no codigo original, ele faz a tecla B ligar o Byakugan junto com o Sharingan, quebrando a sequencia.
2. **Juken/Kaiten/Hakke** e outros jutsus exclusivos de Hyuga: o aprendizado original exige `hyuga_clan`. O Uchiha recebe
   o Byakugan passivo (visao noturna, brilho, gasto de chakra), nao esses jutsus.
3. **Seta para baixo** segue o sistema original (de 4 vai para 3), o que encerra o Rinne-Sharingan e o Modo Combinado, em
   vez de voltar so uma etapa da sequencia nova.
4. Mortes por entidades invocadas sem dono-jogador (ex.: dano sem `getEntity()` do jogador) nao disparam o drop.
5. A textura do olho Mangekyou no combinado usa as texturas do NarutoTo, nao as dos implantes do addon Mangekyou.
6. Se outro mod registrar camadas de olho depois do nosso evento `AddLayers`, elas nao serao suprimidas.

## Verificacao (nada abaixo foi executado em jogo)
Revisado apenas por leitura de codigo: drop 100%, consumo do item, bloqueio de nao Uchiha, Byakugan so com transplante,
pulo direto ao combinado, exigencia de Mangekyou+Rinnegan, persistencia por NBT, sincronizacao. **Nao testados:**
compilacao (inclusive `RenderType` usado na camada), render dos dois olhos, poderes no combinado, compatibilidade real
com cada addon e o GitHub Actions. Teste em um mundo de teste antes de usar.
