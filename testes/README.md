# RPG da Roleta (Roblox)

RPG de mapa aberto. O jogador nasce, gira a roleta, recebe uma raça e joga 14 missões até o dragão Ignaroth.

- 10 raças, de Goblin (24%) a Celestial (0,2%), com despertar em 5 níveis
- 6 regiões, 14 inimigos, 5 deles chefes com ataques avisados no chão
- 60 poderes (6 por raça, 3 na barra), 6 armas, esquiva, poções, contratos, pedras de viagem, baús, progresso salvo
- Sem venda por Robux e sem nada para enviar à parte: corpos, animações e efeitos são código

## Onde mexer

| Quero mudar | Arquivo |
|---|---|
| Poderes, chances, força, preços, missões, falas | `jogo/shared/Config.luau` |
| Curva de nível, vida e dano | `jogo/shared/Regras.luau` |
| Relevo e regiões | `jogo/shared/Mapa.luau` |
| Construções e enfeites | `jogo/server/Mundo.luau` |
| Golpes do jogador e visual das raças | `jogo/client/Personagem.luau` |
| Movimento dos monstros | `jogo/client/Movimento.luau` |
| Efeitos | `jogo/client/Efeitos.luau` |

## Publicar

1. Tenha um jogo criado na conta do Roblox (pode ser o baseplate vazio) e copie o Place ID.
2. No Creator Dashboard, crie uma chave de API na conta do usuário, com `universe:publish` para esse jogo e IP `0.0.0.0/0`.
3. No GitHub, em Settings, Secrets and variables, Actions, crie `ROBLOX_API_KEY` e `ROBLOX_PLACE_ID`.
4. Cada envio à ramificação `rpg-roblox` que mexa no jogo passa a publicar sozinho. **O arquivo substitui tudo o que estiver nesse lugar**, então use um jogo novo.

O avatar do jogo precisa ser R15 (padrão), porque as animações usam as juntas do R15.

## Testar

`python3 ferramentas/testar.py caminho/do/luau goblin` liga servidor e cliente em um Roblox simulado, e um robô joga a campanha com a raça escolhida. Isso não substitui jogar no Roblox: aparência real, desempenho no celular, som e física só dá para avaliar lá.
