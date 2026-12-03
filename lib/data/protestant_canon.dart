import '../models/bible_book.dart';

const _at = Testament.antigo;
const _nt = Testament.novo;
const _pent = BookCategory.pentateuco;
const _hist = BookCategory.historicos;
const _poet = BookCategory.poeticos;
const _pmai = BookCategory.profetasMaiores;
const _pmen = BookCategory.profetasMenores;
const _evan = BookCategory.evangelhos;
const _atos = BookCategory.atos;
const _paul = BookCategory.cartasPaulinas;
const _ger = BookCategory.cartasGerais;
const _apoc = BookCategory.apocalipse;

const List<BibleBook> protestantCanon = [
  // ───────── ANTIGO TESTAMENTO (0..38) ─────────
  // Pentateuco
  BibleBook(0, 'Gênesis', 'Gn', _at, _pent, 'Relata a criação, a queda, o dilúvio e a história dos patriarcas Abraão, Isaque, Jacó e José.'),
  BibleBook(1, 'Êxodo', 'Êx', _at, _pent, 'Conta a libertação de Israel do Egito, os Dez Mandamentos e a construção do tabernáculo.'),
  BibleBook(2, 'Levítico', 'Lv', _at, _pent, 'Apresenta as leis de sacrifícios, sacerdócio e santidade para o povo de Deus.'),
  BibleBook(3, 'Números', 'Nm', _at, _pent, 'Narra os recenseamentos e os 40 anos de Israel no deserto rumo à terra prometida.'),
  BibleBook(4, 'Deuteronômio', 'Dt', _at, _pent, 'Registra os discursos de Moisés que renovam a aliança antes da entrada em Canaã.'),
  // Históricos
  BibleBook(5, 'Josué', 'Js', _at, _hist, 'Descreve a conquista e a divisão da terra de Canaã sob a liderança de Josué.'),
  BibleBook(6, 'Juízes', 'Jz', _at, _hist, 'Mostra o ciclo de pecado, opressão e livramento de Israel por meio dos juízes.'),
  BibleBook(7, 'Rute', 'Rt', _at, _hist, 'Conta a fidelidade de uma moabita que se torna ancestral do rei Davi.'),
  BibleBook(8, '1 Samuel', '1Sm', _at, _hist, 'Narra a passagem de Israel dos juízes para a monarquia com Samuel, Saul e o jovem Davi.'),
  BibleBook(9, '2 Samuel', '2Sm', _at, _hist, 'Relata o reinado de Davi sobre Israel, suas vitórias e suas falhas.'),
  BibleBook(10, '1 Reis', '1Rs', _at, _hist, 'Descreve o reinado de Salomão, a construção do templo e a divisão do reino.'),
  BibleBook(11, '2 Reis', '2Rs', _at, _hist, 'Acompanha os reinos de Israel e Judá até o exílio na Assíria e na Babilônia.'),
  BibleBook(12, '1 Crônicas', '1Cr', _at, _hist, 'Resume as genealogias e o reinado de Davi, com foco na adoração a Deus.'),
  BibleBook(13, '2 Crônicas', '2Cr', _at, _hist, 'Narra de Salomão ao exílio, destacando o templo e os reis de Judá.'),
  BibleBook(14, 'Esdras', 'Ed', _at, _hist, 'Registra o retorno dos exilados e a reconstrução do templo em Jerusalém.'),
  BibleBook(15, 'Neemias', 'Ne', _at, _hist, 'Conta a reconstrução dos muros de Jerusalém e a renovação espiritual do povo.'),
  BibleBook(16, 'Ester', 'Et', _at, _hist, 'Narra como uma rainha judia livra seu povo da destruição na Pérsia.'),
  // Poéticos
  BibleBook(17, 'Jó', 'Jó', _at, _poet, 'Retrata o sofrimento de um homem justo e a soberania e a sabedoria de Deus.'),
  BibleBook(18, 'Salmos', 'Sl', _at, _poet, 'Coletânea de 150 orações e cânticos de louvor, lamento e confiança.'),
  BibleBook(19, 'Provérbios', 'Pv', _at, _poet, 'Reúne ensinamentos práticos de sabedoria para a vida diária.'),
  BibleBook(20, 'Eclesiastes', 'Ec', _at, _poet, 'Reflete sobre o sentido da vida "debaixo do sol" e conclui com o temor a Deus.'),
  BibleBook(21, 'Cantares', 'Ct', _at, _poet, 'Poema de amor que celebra a beleza do amor conjugal.'),
  // Profetas Maiores
  BibleBook(22, 'Isaías', 'Is', _at, _pmai, 'Anuncia juízo e consolo, e profetiza o Servo Sofredor e o Messias.'),
  BibleBook(23, 'Jeremias', 'Jr', _at, _pmai, 'Chama Judá ao arrependimento e anuncia a queda de Jerusalém e a nova aliança.'),
  BibleBook(24, 'Lamentações', 'Lm', _at, _pmai, 'Expressa o luto pela destruição de Jerusalém e a esperança na fidelidade de Deus.'),
  BibleBook(25, 'Ezequiel', 'Ez', _at, _pmai, 'Traz visões de juízo e restauração do profeta no exílio babilônico.'),
  BibleBook(26, 'Daniel', 'Dn', _at, _pmai, 'Mostra a fidelidade de Daniel na Babilônia e visões do reino eterno de Deus.'),
  // Profetas Menores
  BibleBook(27, 'Oseias', 'Os', _at, _pmen, 'Usa o casamento do profeta para ilustrar o amor fiel de Deus por Israel infiel.'),
  BibleBook(28, 'Joel', 'Jl', _at, _pmen, 'Anuncia o dia do Senhor a partir de uma praga de gafanhotos e promete o derramar do Espírito.'),
  BibleBook(29, 'Amós', 'Am', _at, _pmen, 'Denuncia a injustiça social e exige justiça e retidão.'),
  BibleBook(30, 'Obadias', 'Ob', _at, _pmen, 'Profetiza o juízo de Deus sobre Edom por sua violência contra Judá.'),
  BibleBook(31, 'Jonas', 'Jn', _at, _pmen, 'Conta a missão do profeta enviado a Nínive e a misericórdia de Deus.'),
  BibleBook(32, 'Miqueias', 'Mq', _at, _pmen, 'Condena a corrupção e anuncia o governante que nascerá em Belém.'),
  BibleBook(33, 'Naum', 'Na', _at, _pmen, 'Anuncia a queda de Nínive, capital da Assíria.'),
  BibleBook(34, 'Habacuque', 'Hc', _at, _pmen, 'Dialoga com Deus sobre o mal e conclui que o justo viverá pela fé.'),
  BibleBook(35, 'Sofonias', 'Sf', _at, _pmen, 'Alerta para o dia do Senhor e promete restauração ao remanescente.'),
  BibleBook(36, 'Ageu', 'Ag', _at, _pmen, 'Incentiva o povo a reconstruir o templo após o exílio.'),
  BibleBook(37, 'Zacarias', 'Zc', _at, _pmen, 'Traz visões e promessas messiânicas para animar a reconstrução do templo.'),
  BibleBook(38, 'Malaquias', 'Ml', _at, _pmen, 'Último livro do AT: repreende a frieza espiritual e anuncia o mensageiro que viria.'),

  // ───────── NOVO TESTAMENTO (39..65) ─────────
  // Evangelhos
  BibleBook(39, 'Mateus', 'Mt', _nt, _evan, 'Apresenta Jesus como o Messias e Rei prometido, cumprindo as Escrituras.'),
  BibleBook(40, 'Marcos', 'Mc', _nt, _evan, 'Retrata Jesus como o Servo em ação, com ênfase em seus milagres e na cruz.'),
  BibleBook(41, 'Lucas', 'Lc', _nt, _evan, 'Narra a vida de Jesus com ênfase em sua compaixão pelos marginalizados.'),
  BibleBook(42, 'João', 'Jo', _nt, _evan, 'Revela Jesus como o Filho de Deus, para que todos creiam e tenham vida.'),
  // Atos
  BibleBook(43, 'Atos', 'At', _nt, _atos, 'Conta o nascimento da Igreja e a expansão do evangelho pelo poder do Espírito Santo.'),
  // Cartas Paulinas
  BibleBook(44, 'Romanos', 'Rm', _nt, _paul, 'Expõe o evangelho da justificação pela fé em Cristo.'),
  BibleBook(45, '1 Coríntios', '1Co', _nt, _paul, 'Corrige divisões e desordens em Corinto e ensina sobre o amor e a ressurreição.'),
  BibleBook(46, '2 Coríntios', '2Co', _nt, _paul, 'Defende o ministério apostólico de Paulo e fala de consolo e generosidade.'),
  BibleBook(47, 'Gálatas', 'Gl', _nt, _paul, 'Defende a liberdade em Cristo contra a salvação pelas obras da lei.'),
  BibleBook(48, 'Efésios', 'Ef', _nt, _paul, 'Mostra a unidade da Igreja e a riqueza das bênçãos em Cristo.'),
  BibleBook(49, 'Filipenses', 'Fp', _nt, _paul, 'Carta de alegria e gratidão que exorta à humildade seguindo o exemplo de Cristo.'),
  BibleBook(50, 'Colossenses', 'Cl', _nt, _paul, 'Proclama a supremacia de Cristo sobre todas as coisas.'),
  BibleBook(51, '1 Tessalonicenses', '1Ts', _nt, _paul, 'Encoraja os crentes a viver em santidade e a esperar a volta de Cristo.'),
  BibleBook(52, '2 Tessalonicenses', '2Ts', _nt, _paul, 'Esclarece dúvidas sobre o dia do Senhor e exorta a perseverar no trabalho.'),
  BibleBook(53, '1 Timóteo', '1Tm', _nt, _paul, 'Orienta Timóteo sobre a ordem e a liderança na igreja.'),
  BibleBook(54, '2 Timóteo', '2Tm', _nt, _paul, 'Últimas palavras de Paulo, exortando Timóteo a permanecer fiel.'),
  BibleBook(55, 'Tito', 'Tt', _nt, _paul, 'Instrui Tito a organizar as igrejas em Creta e a promover boas obras.'),
  BibleBook(56, 'Filemom', 'Fm', _nt, _paul, 'Pede a Filemom que receba de volta, como irmão, o escravo Onésimo.'),
  // Cartas Gerais
  BibleBook(57, 'Hebreus', 'Hb', _nt, _ger, 'Mostra a superioridade de Cristo sobre a antiga aliança e chama à perseverança.'),
  BibleBook(58, 'Tiago', 'Tg', _nt, _ger, 'Ensina que a fé verdadeira se demonstra em obras e em sabedoria prática.'),
  BibleBook(59, '1 Pedro', '1Pe', _nt, _ger, 'Consola cristãos que sofrem, chamando-os à esperança e à santidade.'),
  BibleBook(60, '2 Pedro', '2Pe', _nt, _ger, 'Alerta contra falsos mestres e exorta a crescer no conhecimento de Cristo.'),
  BibleBook(61, '1 João', '1Jo', _nt, _ger, 'Ensina a ter comunhão com Deus, andar na luz e amar os irmãos.'),
  BibleBook(62, '2 João', '2Jo', _nt, _ger, 'Adverte a permanecer na verdade e no amor e a evitar falsos mestres.'),
  BibleBook(63, '3 João', '3Jo', _nt, _ger, 'Elogia a hospitalidade de Gaio e repreende o orgulho de Diótrefes.'),
  BibleBook(64, 'Judas', 'Jd', _nt, _ger, 'Exorta a batalhar pela fé contra falsos mestres infiltrados.'),
  // Profecia
  BibleBook(65, 'Apocalipse', 'Ap', _nt, _apoc, 'Revela a vitória final de Cristo, o juízo e a nova criação.'),
];

BibleBook? bookBefore(int index) => index > 0 ? protestantCanon[index - 1] : null;

BibleBook? bookAfter(int index) =>
    index < protestantCanon.length - 1 ? protestantCanon[index + 1] : null;
