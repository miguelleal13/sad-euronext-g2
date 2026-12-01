# Pendentes do Miguel

Coisas do modelo que ficaram "provisórias" e que tenho de mudar mais tarde. Risco quando fizer.

## Semana 2: colares, reservas e leilão
- [x] **`collarHit`** (Stock): trocar `return false;` pelo código dos colares (guião, secção 6).
- [x] **Statechart do Stock**: Continuous → ReservDynamic / ReservStatic / ReservStatic10 → Auction → Continuous (guião, secção 6).
- [x] Funções **`startHalt`**, **`endHalt`** e **`runAuction`** no Stock (guião, secção 6).
- [x] Correr os testes (`runTests = true`, `nNoise = 0`): o **teste 5** tem de passar a **OK**.

## Quando a Margarida entregar a instrumentação (semana 2) ✅ feito a 27/10
- [x] Copiar do Main dela: os parâmetros `collarSet`, `customDyn`, `customStat` e `scenario`, as variáveis `label`, `runId`, `peakPrice`, `maxDrawdown`, `nHalts` e `timeHalted`, os 2 Text File (`pricesFile`, `haltsFile`) e o `logEvent`.
- [x] **On startup** do Main: juntar o código dela (o `switch (collarSet)` e o `label`) ao meu `if (runTests) stock.testBook();`.
- [x] **On destroy** do Main: `pricesFile.close(); haltsFile.close();`
- [x] **`startHalt`** (Stock): por agora tem só 4 linhas. Acrescentar antes do `main.broadcast("HALT");`:
  ```java
  main.nHalts++;
  ```
- [x] **`endHalt`** (Stock): por agora tem só o `broadcast`. Acrescentar antes do `main.broadcast("REOPEN");`:
  ```java
  main.haltsFile.println(main.label + ";" + main.runId + ";" + haltStart + ";" + time() + ";"
                         + prePrice + ";" + lastPrice);
  main.timeHalted += time() - haltStart;
  ```

## Experiências da Margarida (quando entrar a Matilde)
- [x] (27/10) Copiar do modelo `sandbox/margarida/margarida.alp` as experiências **Cenario1, Cenario2 e Cenario4** (Projects → Ctrl+C → Ctrl+V no `Euronext_Main`). Só depois de existirem os parâmetros da Matilde (`shockOn`, `shockTime`, `shockSize`…), senão não compilam.

## Relatório
- [x] Secções do João juntas ao relatório principal (26/10).
- [x] Escritas: 1 Introduction, 2 Problem Description, 4.1 Modelling Approach (26/10).

## Sempre que entrar um agente novo (semanas 2–3)
Integrados a 27/10: Fundamentalist e Chartist (João), com a rede dos chartists no On startup. NewsAgent e MarketMaker (Matilde) e experiências Cenario1/2/4 (Margarida) também integrados a 27/10. Cenario3 (Margarida) integrado a 11/11. Ecrã inicial e dashboard (Matilde) e as 13 experiências finais (Margarida, com o `label` completo) integrados a 01/12 no `model/Euronext_Main`; testes do livro 11 PASS, Cenario2 corre sem erros.

Tirar as `//` da linha desse agente em:
- [ ] **`onFill`** (Main): Fundamentalist · Chartist · MarketMaker
- [ ] **`broadcast`** (Main): fundamentalists · chartists · marketMaker · news
- [ ] Criar a população com o nome do CONTRATO e **Initial number of agents** = parâmetro (`nFundamentalists`, `nChartists`, …), nunca um número fixo.
- [ ] Copiar os parâmetros novos que a pessoa criou no Main dela.
- [ ] Quando entrar o Chartist: acrescentar `+ "_n" + nChartists` ao `label` (On startup).
- [ ] Depois de cada integração: Build → `testBook` (tudo OK) → Run → pedir ao Claude para fazer commit.

## Aspeto visual (semana 3, com a Matilde)
- [ ] **Localização das populações**: `noiseTraders` (e as próximas) estão fora do retângulo azul, por isso os bonecos não aparecem na simulação. A Matilde define o layout; mover para onde ela disser.
- [ ] **Time Plot provisório** do preço: a Matilde substitui pelo dashboard final. Apagar o meu quando o dela entrar.
- [ ] Parâmetros, variáveis e funções ficam **fora** do retângulo azul (o retângulo é o ecrã da simulação).

## Configuração
- [ ] `runTests`: tem de ficar **false** no modelo do GitHub (só passa a true quando corro os testes).
- [ ] Simulation: Stop time **61200** (120 dias). A Margarida usa 127500 (250 dias) no baseline, nas experiências dela.
- [x] Tempo de uma corrida de 120 dias (só 30 noise traders, sem log): **< 5 s** em virtual time (23/10).
- [ ] **Voltar a cronometrar depois da integração** (semana 3): com ~100 agentes e o log da Margarida a cada minuto vai ser mais lento. Passar o tempo à Margarida para ela planear as replicações.
- [x] Limites da PLE confirmados (23/10): ver `docs/LIMITES_PLE.md`. Nenhum limite nos afeta; regra: máximo 10 tipos de agente (vamos em 7) e não criar agentes durante a simulação.

## Para a calibração (passar ao João e à Margarida) — 1.ª corrida do modelo completo, 27/10
Corrida: nNoise 30, nFundamentalists 40, nChartists 30, choque de −10% ao minuto 600. O mecanismo funciona (queda em cascata de 0.50 para ~0.41, colares de 3 e 10 min, estabilização), mas:
- [ ] Há reservas antes do choque (min 33, 70, 198, 244); a primeira dura 10 min. Num mercado calmo deviam ser raras → pouca liquidez perto do preço? (`nNoise`, `mmQty`, `orderLife`).
- [ ] Depois da queda o preço anda "aos degraus" (poucos negócios) → ver `cash`/`position` dos fundamentalistas e chartists depois do choque (sem dinheiro / sem ações?).
- [ ] O preço estabiliza em ~0.43, abaixo do novo valor fundamental (~0.44–0.45).

## Para outros confirmarem (não é código meu)
- [x] (09/11) João: confirmar no manual da Euronext o que acontece quando o leilão de reabertura não consegue fixar preço dentro do colar de ±6% (pressuposto 36). Confirmado no Trading Manual (05/07/2021), secção 4.2.4: a regra do modelo é igual à da Euronext.
- [ ] João: confirmar no documento *Trading safeguards* da Euronext os valores dos colares para o BCP (±3% / ±8%, 3 / 10 min) e citar com data.
- [ ] João: pressuposto nº 3 (só negociação contínua 08:00–16:30; sem pré-abertura nem leilões de abertura e fecho).

## Defaults calibrados no Main ✅ feito a 11/11 (calibração fechada na ronda 7b; o Main passou a ser o margarida_v2.alp)
Lista provisória do João (09/11); mudar tudo de uma vez, de preferência copiando as peças do `margarida_v2.alp`:
- [x] `nChartists` = 13
- [x] `newsRate` = 0.002
- [x] NewsAgent, transição das notícias: Action `normal(0.02, 0)` + `main.activity *= Math.exp(main.activityNewsJump);`; Rate fica `main.newsRate` (a ronda 8 foi desfeita)
- [x] Fundamentalist e Chartist: `cash` = 1e9 e `position` = 1000000000
- [x] Atividade dos noise traders: parâmetros `activityPersist`, `activitySigma`, `activityNewsJump`, variável `activity`, evento `activityEvent` e quantidade das ordens × `activity`
- [x] Depois: testes do livro → repor parâmetros normais → atualizar CONTRATO e a tabela de parâmetros do relatório → commit

## Modelo final da calibração: ronda 8b, A2 ✅ feito a 14/11
- [x] Main passou a ser a cópia `sandbox/margarida/Euronext_8b/Euronext_8b.alp` com `useAttChart` = true e `attWeight` = 0.6 (`tradeDuringHalt` = true já vinha); tirados do Cenario1 os valores da opção C (`attWeight` 0.3, `useAttNoise` true)
- [x] CONTRATO e relatório (tabela do Main, noise traders) atualizados
- [x] Testes do livro (11 PASS) → Ctrl+S → commit
- [ ] João: Apêndices D e E, pressupostos (30 relaxado, atenção) e resposta ao professor

## Modelo final: Euronext_real (ronda 11) ✅ passado a 24/11
- [x] `sandbox/matilde/Euronext_real.alp` passou a `model/Euronext_Main/Euronext_Main.alp` (igual ao `Euronext_real2526_t2` da Margarida; nome do modelo e título da experiência `Teste` corrigidos). Cópia do A2 em `C:/Users/ASUS/Desktop/MSc/SAD/Euronext_Main_backup_A2.alp`
- [x] CONTRATO, relatório (tabela do Main, noise traders, limitações) atualizados
- [ ] Testes do livro → Ctrl+S → commit
- [ ] Matilde: parâmetro `startDay` (choque a 5/09/2024, janela 13/06/2024 → 27/11/2024); integrar quando ela mandar
- [ ] João: teste fora da amostra 2020–21 (dados e instruções a caminho) antes dos cenários finais
- [ ] Atualizar os meus resumos (`docs/RESUMO_MODELO`, `GUIA_COMPLETO`, `CALIBRACAO_EXPLICADA`, `FACTOS_MODELO_VS_BCP`): ainda dizem A2 e 6 de 7
