# Política de Privacidade do Freya

**Versão 1.0 · 6 de dezembro de 2026**

Esta política explica quais dados o Freya guarda sobre você, para quê, por quanto tempo, com quem
eles ficam e como você pode apagá-los ou pedir uma cópia. Ela vale para o aplicativo Freya (Android) e
para a API que o atende.

O Freya é uma ferramenta de apoio ao raciocínio clínico veterinário em dermatologia. Serve para
estudo e apoio, **nunca como diagnóstico**.

**Em resumo:** para criar uma conta, guardamos seu e-mail, seu nome e a sua senha (esta só em forma de
hash, que não permite recuperar a senha). Guardamos também o que você faz no app: tentativas de casos,
progresso, recompensas. Você pode exportar tudo isso e excluir a conta pelo próprio app. Algumas cópias
técnicas demoram a sair, e dizemos abaixo quais e por quanto tempo.

## 1. Quem é o controlador

O controlador dos seus dados, isto é, quem decide como eles são tratados, é a pessoa física
**Cristóvão Augusto Vieira de Freitas**.

## 2. Encarregado e canal para falar sobre seus dados

- **Encarregado pelo tratamento de dados pessoais:** o próprio controlador, **Cristóvão Augusto Vieira de Freitas**.
- **Canal do titular:** **cristovaoaugusto.v.f.88@gmail.com**. Use este e-mail para qualquer pedido
  sobre seus dados, dúvidas ou reclamações.

## 3. Que dados tratamos, para quê e por quanto tempo

### Quando você tem conta

| Dado | Para que serve | Base legal (LGPD, Art. 7º) | Por quanto tempo |
|---|---|---|---|
| `email` e `nome` (colunas de dados pessoais da tabela de contas) | criar a conta, entrar no app, identificar você | execução de contrato, inciso V | enquanto a conta existir |
| Senha | entrar na conta. Guardamos só o hash (Argon2id), nunca a senha | execução de contrato, inciso V | enquanto a conta existir |
| Sessão: data de criação e validade, e um código que identifica o login (guardado em forma de hash) | manter você logado | execução de contrato, inciso V | até a sessão expirar (90 dias) ou você sair; some junto com a conta |
| Tentativas de casos clínicos e suas decisões, progresso e avaliações das trilhas, recompensas (conquistas e missões) e o progresso calculado a partir delas (XP, nível, sequência de dias) | mostrar seu progresso e o histórico de estudo | execução de contrato, inciso V | enquanto a conta existir |
| Papel da conta (estudante, curador ou administrador) | liberar ou negar ações | execução de contrato, inciso V | enquanto a conta existir |

Nós **não** usamos consentimento como base legal para a conta. O tratamento é necessário para
entregar o serviço que você pediu ao se cadastrar.

### Dados técnicos e de segurança

| Dado | Para que serve | Base legal (LGPD, Art. 7º) | Por quanto tempo |
|---|---|---|---|
| Registro de requisições da hospedagem, guardado no bucket próprio: **endereço IP, User-Agent** (identificação do aparelho ou do programa) e endereço acessado; e o **registro de login bem-sucedido**: identificador interno da conta (UUID), endereço IP, data e hora, e um código técnico de rastreamento da requisição (`correlation_id`), que não é dado pessoal novo | cumprir o Art. 15 do Marco Civil da Internet (Lei 12.965/2014); fornecido a terceiros só por ordem judicial (o próprio titular pode pedir os seus, ver seção 8) | obrigação legal (Art. 7º, II) | **6 meses (186 dias)**, sob sigilo e com acesso restrito; leitura só do controlador |
| A mesma requisição, cópia no registro geral da hospedagem (`_Default`) | segurança, detecção de abuso e diagnóstico de falhas | legítimo interesse (Art. 7º, IX) | 30 dias |
| Eventos de segurança do aplicativo (por exemplo, falhas de autenticação), que podem incluir o IP | detectar tentativas de invasão | legítimo interesse, inciso IX | 30 dias |
| Contador de tentativas de login, guardado com **e-mail e IP em forma de hash** (SHA-256, sem sal: é pseudonimizado, **não anônimo**) e a hora da janela de 1 minuto | limitar tentativas de adivinhar senha | legítimo interesse, inciso IX | a limpeza só roda depois de um login bem-sucedido e apaga janelas com mais de 1 hora; **não há limpeza agendada** e a exclusão da conta **não** remove essas linhas |
| Identificador interno da conta (um código UUID, sem nome nem e-mail) em eventos de registro: `titular_id` nos eventos `conclusao` e `progresso_agregado`, e `usuario_id` em eventos de segurança e de erro da conta (entrada, troca de parâmetros da senha, autorização, exclusão, exportação) | combater fraude no ganho de pontos, medir o custo do cálculo de progresso, **diagnóstico de falhas** e permitir o atendimento e a recuperação do banco | legítimo interesse, inciso IX | **30 dias**, exceto o `usuario_id` do login bem-sucedido, que tem a guarda de 186 dias da linha de registros de requisição |

Esses eventos nunca levam seu e-mail, seu nome, sua senha ou o conteúdo das suas respostas. O IP aparece
nos eventos de falha de autenticação do aplicativo e no registro de login bem-sucedido (que também guarda o identificador da conta). Se um cliente enviar o cabeçalho `X-Instalacao-Id`,
o servidor registra esse identificador de instalação nos eventos de **edição de conteúdo clínico**; o app
oficial não o envia.

Contamos também o **volume total** de conclusões por hora (métrica `freya_conclusoes`) para detectar
uso anormal. Essa métrica **não tem rótulo de pessoa**: ela conta quantas conclusões houve no total,
não quem as fez. Outras métricas de operação usam apenas rótulos como papel da conta, origem do pedido
e motivo de uma recusa, nunca identificadores de pessoa.

## 4. Se você usa o app sem conta (convidado)

O app funciona sem cadastro. Nesse caso, o servidor guarda as suas tentativas de casos com o campo de
titular vazio (`usuario_id` nulo): **no banco, a tentativa não se liga a nome, e-mail nem conta**, e por
isso ela não entra na exportação nem na exclusão de uma conta. Isso não quer dizer anonimato total: por
até 6 meses (186 dias), o registro de requisições da hospedagem (IP e User-Agent, seção 3) pode ligar o seu IP à
requisição que criou a tentativa. Guardamos essas tentativas com base no **legítimo interesse** (Art. 7º,
IX) em manter o app funcionando para quem não tem conta e em entender como os casos clínicos são usados.
**Hoje não há prazo de retenção** para as tentativas de convidado no servidor: o código não as apaga
automaticamente. Quando definirmos um prazo, ele entra numa nova versão desta política. Como a tentativa
não guarda nada que identifique você, não conseguimos localizá-la a seu pedido; você pode se opor a esse
tratamento pelo canal da seção 2 (ver seção 8).

O que o app guarda no seu aparelho você apaga pela ação **"Apagar dados deste aparelho"**, que também
vale para convidados.

## 5. Autoria de edições: o código que continua depois da exclusão

Quando uma conta com permissão de curadoria edita ou publica conteúdo clínico (fichas, trilhas), o
sistema registra **o código interno da conta (UUID)**, e não o nome ou o e-mail, em dois campos:
`auditoria_conteudo.usuario_id` (trilha de auditoria das edições) e `trilha_versao.publicado_por`
(quem publicou uma versão de trilha).

Esses dois registros **não são apagados quando a conta é excluída**. A trilha de auditoria não pode ser
alterada, e apagar o rastro do que foi editado tiraria dela a razão de existir. Depois da exclusão, o
código continua lá, mas não aponta mais para ninguém: o e-mail e o nome que o identificavam deixam de
existir. Tratamos isso como **pseudonimização**, com base no **legítimo interesse** (Art. 7º, IX) em
manter a integridade e a rastreabilidade do conteúdo clínico (Art. 10, I). O código fica só com o
controlador, sem acesso de terceiros, e não é usado para identificar você de novo. Você pode se opor a
essa retenção (seção 8); se o pedido não puder ser atendido sem desfazer a trilha de auditoria,
responderemos explicando o motivo.

Hoje o campo `trilha_versao.publicado_por` não é preenchido pela ingestão de trilhas.

Há ainda `auditoria_conteudo.editor_rotulo`, que guardou um **apelido que o próprio editor declarava**, em
texto livre, até a task 0112. O
código não verificava nem limitava esse texto e não conferimos cada linha antiga: ali pode haver um
apelido que identifique alguém, e, como a trilha não pode ser alterada, ele não sai com a exclusão.

## 6. O que acontece quando você exclui a conta

A exclusão pelo app é **imediata e definitiva**: apagamos a conta e tudo que se prende a ela no banco (sessões,
tentativas, decisões, progresso, avaliações e recompensas). Os registros de log (as cinco coisas que não
somem na hora, abaixo) seguem os seus prazos e não saem com a conta. Não existe "desfazer". Depois da exclusão,
você pode criar uma conta nova com o mesmo e-mail, mas ela começa vazia.

Cinco coisas **não** somem na hora, e você precisa saber:

1. **Cópia de recuperação do banco: até 6 horas.** O banco de dados guarda o histórico das últimas 6
   horas (recuperação a um ponto no tempo, PITR) para recuperação de desastre. Seu dado pode continuar nessa cópia por até esse tempo.
   Se um dia precisarmos restaurar o banco a um ponto anterior, contas já excluídas podem reaparecer
   nesse ponto. Nesse caso, reaplicamos a exclusão antes de reabrir o serviço, a partir do
   registro de atendimento descrito abaixo.
2. **Registros de requisição (IP, User-Agent e endereço acessado) e registro de login bem-sucedido
   (identificador da conta, IP, data e hora): 6 meses (186 dias).** Guardamos por
   obrigação legal (Marco Civil da Internet, Lei 12.965/2014, Art. 15), sob sigilo e com acesso restrito.
   Eles **não são apagados com a conta**: a lei manda guardar, e a LGPD admite a conservação por
   obrigação legal mesmo depois do fim do tratamento (Art. 16, I). Passado o prazo, o registro expira.
   **Eventos de log de aplicação** (inclusive os códigos internos da seção 3, exceto o login bem-sucedido
   do item acima): até 30 dias, e também **não são apagados com a conta**.
3. **O código de autoria** da seção 5, nos casos em que você tenha editado ou publicado conteúdo.
4. **O contador de tentativas de login** (e-mail e IP em hash, seção 3): a exclusão da conta não o
   remove; ele só sai na limpeza que roda após um login bem-sucedido, para janelas com mais de 1 hora.
5. **Os e-mails do atendimento.** Se você fizer o pedido por e-mail, a sua mensagem e o e-mail que
   enviamos (inclusive o anexo com o arquivo exportado, que traz os dados da conta listados na seção 8) ficam na caixa Gmail do
   controlador. Apagamos a conversa e os e-mails enviados ao concluir o atendimento e, no máximo, em
   **30 dias contados do seu pedido**, para qualquer tipo de pedido.

Há ainda o **registro de atendimento**. Quando um pedido é atendido por e-mail, o operador anota a data,
o tipo do pedido (exportação ou exclusão) e o código interno da conta, **sem e-mail nem nome**. A anotação
existe para que se possa reaplicar uma exclusão se o banco for restaurado, e é guardada por **12
meses** e depois apagada, inclusive das cópias. O registro é um arquivo local do controlador, com cópia
sem histórico de versões (se houver versões, elas são apagadas junto).

## 7. Com quem compartilhamos: operadores e transferência internacional

Não vendemos seus dados e não os usamos para propaganda. Usamos quatro serviços de terceiros para operar
o Freya:

| Operador | O que faz | Onde ficam os dados | Quais dados |
|---|---|---|---|
| **Google Cloud** | executa a API (Cloud Run) e guarda registros e métricas (Cloud Logging e Monitoring) | API em **São Paulo, Brasil** (`southamerica-east1`); registros e métricas em **local global**, que pode incluir servidores fora do Brasil | dados que passam pela API; IP e User-Agent (registros de requisição, 6 meses), identificador da conta e IP do login bem-sucedido (6 meses) e eventos de log (30 dias) |
| **Neon** (sobre a infraestrutura da AWS) | banco de dados PostgreSQL | **Estados Unidos** (`aws-us-east-1`) | todos os dados da seção 3 que ficam no banco: conta, sessões, tentativas, progresso, recompensas, trilha de auditoria |
| **Google (Gmail)**, e-mail do controlador | recebe o seu pedido e entrega a exportação, quando o atendimento é por e-mail | conforme os servidores do Google (pode incluir fora do Brasil) | o conteúdo do pedido, o seu endereço de e-mail e o arquivo exportado enviado a você (os dados da conta listados na seção 8); a conversa e os e-mails enviados (a exportação vai sempre como anexo) ficam lá até serem apagados (ao concluir o atendimento e, no máximo, em 30 dias contados do pedido) |
| **GitHub** | guarda o código e o conteúdo clínico exportado (fichas e casos) | fora do Brasil | **somente conteúdo clínico**, sem e-mail, nome, senha, tentativas ou progresso |

### Transferência internacional (Art. 33 da LGPD)

Parte dos seus dados sai do Brasil: o banco fica nos Estados Unidos e os registros do Google Cloud ficam
em local global. A transferência acontece porque o serviço depende dessa infraestrutura. Parte dela
serve à execução do contrato da conta, parte ao cumprimento de obrigação legal (registros de acesso) e
parte (registros de segurança e de diagnóstico) ao legítimo interesse.

- **Dados da conta e registros de acesso:** a transferência é necessária para executar o contrato da
  conta (Art. 7º, V) e para cumprir a obrigação legal de guardar registros de acesso (Art. 7º, II). Por
  isso ela se apoia no **Art. 33, IX**.
- **Registros de segurança e de diagnóstico (legítimo interesse):** o Art. 33, IX não cobre o legítimo
  interesse, e não afirmamos outro enquadramento do Art. 33 para eles. Reduzimos esses registros ao
  mínimo: não levam e-mail, nome nem senha, e são apagados em 30 dias (seção 3).

## 8. Seus direitos (Art. 18) e como exercê-los

Você pode, a qualquer momento, pedir:

- **confirmação** de que tratamos seus dados e **acesso** a eles;
- **correção** de dados incompletos ou errados;
- **portabilidade**: receber seus dados num arquivo (JSON);
- **eliminação** dos dados tratados com base em contrato;
- **informação** sobre com quem compartilhamos os dados;
- **oposição**: se um tratamento feito sem o seu consentimento descumprir a LGPD, você pode se opor a ele (Art. 18, § 2º). Os tratamentos feitos por **legítimo interesse** são: a cópia das requisições no registro geral, os eventos de segurança e o identificador da conta em eventos de registro (seção 3, 30 dias); o contador de tentativas de login (seção 3); as tentativas de convidado (seção 4); e o código de autoria mantido após a exclusão (seção 5). Os registros de acesso de 186 dias são obrigação legal e não entram na oposição;
- **revisão** de pedidos já feitos e **reclamação à ANPD** (Autoridade Nacional de Proteção de Dados).

**Pelo próprio app (autoatendimento):** abra **Conta** e escolha **exportar dados** ou **excluir
conta**. A exclusão pede a sua senha, para confirmar que é você.

**Pelo e-mail** cristovaoaugusto.v.f.88@gmail.com: escreva **do endereço cadastrado na conta**. Se
escrever de outro, responderemos ao endereço cadastrado e pediremos confirmação. Nunca pediremos a sua
senha, por nenhum canal. Entregamos a exportação ao endereço cadastrado e executamos a exclusão pelo
mesmo procedimento do app. Nossa meta é responder em até **15 dias** com a declaração completa sobre os seus dados (Art. 19, II), e mais rápido sempre que der.

**Registros de acesso não entram no arquivo exportado pelo app.** Os registros de requisição e de login (IP,
data e hora, identificador da conta) ficam guardados no registro de acesso da hospedagem, por 186 dias, e não
fazem parte do arquivo que você exporta pelo app. Você pode pedi-los ao controlador pelo canal acima, com a
mesma confirmação de identidade do atendimento por e-mail (escrever do endereço cadastrado, ou responder ao
endereço cadastrado quando pedirmos confirmação). Terceiros só recebem esses registros por ordem judicial
(Marco Civil da Internet, Art. 15, §1º e Art. 22). O seu pedido é o direito de **acesso** da LGPD (Art. 18,
II, e Art. 19), e a confirmação de identidade existe para que esses registros não sejam entregues a outra
pessoa.

O que a exportação traz: seu perfil (e-mail, nome, papel), metadados das sessões (nunca o código de
login), tentativas e decisões, progresso das trilhas, recompensas, o progresso calculado (XP, nível,
sequência) e os metadados das edições que você fez (o quê, quando, sem o conteúdo alterado). Respostas
de uma prova que ainda está em andamento não trazem o gabarito.

## 9. Segurança

A senha é guardada com hash Argon2id. No Android, o código de sessão fica no armazenamento protegido do
aparelho (KeyStore). Nenhuma medida elimina todo o risco; se acontecer um incidente que afete seus
dados, avisaremos você e a ANPD conforme a lei.

## 10. Mudanças nesta política e onde ela é publicada

Quando mudarmos o que fazemos com seus dados, publicaremos uma nova versão, com a data e o número da
versão no topo, e registraremos a alteração no histórico abaixo. O texto desta política está
disponível em **https://mclovin137.github.io/freya-privacidade/**.

## Histórico de versões

| Versão | Data | Mudança |
|---|---|---|
| 1.0 | 2026-12-06 | primeira versão publicada |
