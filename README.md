# Nayax Shop

Projeto desenvolvido como parte da avaliação técnica para a vaga de Desenvolvedor Mobile da Nayax.

| Light Theme | Dark Theme |
| :---: | :---: |
| ![Light Theme](docs/ui/screenshot_light.png) | ![Dark Theme](docs/ui/screenshot_dark.png) |

## Sobre o desenvolvimento

Tratei esse projeto como uma entrega para um cliente. Minha intenção foi atender ao escopo solicitado e tomar decisões de arquitetura proporcionais às necessidades do aplicativo.

Costumo registrar minhas linhas de raciocínio durante o desenvolvimento de projetos, geralmente em papel ou em um bloco de notas no computador. Neste projeto, organizei esses registros em uma timeline e decidi disponibilizá-los no repositório por considerar que meu processo de investigação e desenvolvimento pode ter algum valor na avaliação.

- [Timeline de desenvolvimento](docs/timeline)
- [Sobre os documentos de timeline](docs/timeline/000-Read.txt)

## Arquitetura

O Nayax Shop é uma aplicação relativamente simples, mas temos como requisito os testes unitários. Isso influenciou minha escolha de arquitetura, pois precisava conseguir testar os componentes de forma isolada.

Optei pelo MVVM por ser um padrão que funciona bem com a natureza declarativa do Flutter. Os widgets reagem às mudanças de estado das ViewModels, que por sua vez não precisam conhecer a interface.

Não temos regras de negócio que, na minha avaliação, justifiquem implementar e manter uma camada de domínio independente com casos de uso.

Organizei o projeto por features, uma de autenticação e outra de produtos, cada uma com seus models, repositories, cubits e views. O que é compartilhado entre elas fica no core.

Separei os contratos dos repositories de suas implementações pra que as ViewModels não precisem conhecer como os dados são recuperados. Posso alterar ou substituir um repository sem precisar modificar as ViewModels, desde que mantenha o contrato.

### Gerenciamento de estado

Considerei utilizar o ChangeNotifier, mas achei interessante trabalhar com estados imutáveis nesse projeto. Na troca de categoria, por exemplo, preciso alterar a categoria selecionada, limpar os produtos e reiniciar a paginação. Com o Cubit consigo fazer isso em uma única emissão de estado.

Outro motivo da escolha foi ter acesso às transições de estado através de streams. Nos testes unitários consigo validar toda a sequência de estados emitidos durante uma operação.

Entre Bloc e Cubit, optei pelo Cubit pela simplicidade de implementação. As interações do usuário podem ser tratadas diretamente por métodos das ViewModels, sem precisar definir eventos.

Faço a injeção das dependências por construtor e utilizo o RepositoryProvider e o BlocProvider, do próprio flutter_bloc, pra disponibilizar as instâncias na árvore de widgets.

### Navegação

Utilizei o Navigator do Flutter. Temos poucas telas, não precisamos trabalhar com deep linking nem recuperar a sessão na inicialização do aplicativo. O Navigator já atende ao fluxo de navegação que temos.

### Comunicação com a API

Já tenho experiência tanto com o http quanto com o Dio. Ambas atenderiam ao projeto, mas o Dio oferece alguns recursos que facilitaram a implementação dos repositories:

- Serialização e desserialização automática de JSON.
- Configuração de baseUrl e timeouts diretamente na instância.
- Identificação de diferentes tipos de falhas através da DioException.

Durante a investigação da API, identifiquei um padrão nas respostas de erro que permite utilizar as próprias mensagens retornadas pelo servidor.

Como os dois repositories precisam fazer esse mesmo tratamento, centralizei a lógica em uma classe, o ErrorMapper. Ela também trata erros de conexão, timeouts e falhas inesperadas. Pros Cubits, o erro recebido é sempre um ErrorResponse, independente do tipo de exceção que ocorreu no repository.

## Alguns cuidados durante a implementação

### Autenticação

Durante a investigação da API, validei se seria possível implementar a persistência de sessão, recuperar o usuário autenticado e renovar os tokens após sua expiração.

A API suporta esse fluxo, mas como a persistência não faz parte do escopo, mantive os dados do usuário apenas em memória.

### Catálogo de produtos

O catálogo foi a parte do projeto que exigiu mais atenção. Temos o carregamento dos produtos e das categorias, a paginação e a possibilidade de o usuário trocar de categoria enquanto uma requisição está em andamento.

Alguns cuidados que tomei:

- Carregar produtos e categorias simultaneamente, com estados de carregamento e erro independentes.
- Não requisitar uma página enquanto outra está sendo carregada.
- Atualizar os parâmetros de paginação somente quando a requisição for bem-sucedida.
- Manter os produtos já recuperados caso ocorra um erro ao paginar.
- Ignorar o retorno de uma requisição caso o usuário tenha alterado a categoria durante o carregamento.
- Trabalhar com o estado atual do Cubit ao receber o retorno de uma requisição, evitando perder alterações feitas enquanto ela estava em andamento.

Pra construir a interface do catálogo, utilizei o CustomScrollView com slivers. Dessa forma consigo ter o cabeçalho, a grid de produtos e o rodapé na mesma área de rolagem, construindo os cards sob demanda.

Também considerei um cenário em que a paginação poderia não funcionar como esperado: em telas maiores, a primeira página de produtos pode não ocupar espaço suficiente pra permitir a rolagem. Nesse caso, o carregamento da próxima página precisa acontecer mesmo sem o usuário rolar a tela.

## Interface

Desenvolvi em conjunto com o ChatGPT o protótipo visual do aplicativo e as paletas de cores pros temas light e dark. A ideia foi ter uma referência pra implementação das telas, sem precisar seguir fielmente o protótipo.

Utilizei o Material 3 e defini algumas padronizações:

- ColorScheme: cores de cada tema, utilizando a estrutura que o Flutter já oferece.
- AppSpacing: espaçamentos.
- AppRadius: raios de borda.
- AppTheme: configuração dos temas e personalização dos componentes do Material.

Uma decisão que tomei na definição dos espaçamentos e raios de borda foi trabalhar com múltiplos de 4. Já havia observado esse padrão em outros design systems, conhecido como 4-point grid.

- [Protótipo visual](docs/ui/nayax-shop-prototype.pdf)
- [Paleta de cores](docs/ui/color-palette.json)

## Testes unitários

Pra definir o que testar, considerei as responsabilidades de cada classe e o impacto de uma falha no seu comportamento.

Utilizei o flutter_test pra escrever e executar os testes e o Mocktail pra mockar as dependências.

Organizei os testes seguindo o padrão AAA (Arrange, Act, Assert). Também separei os exemplos de respostas JSON da API em fixtures pra não precisar declarar essas estruturas dentro dos testes.

Os testes foram organizados por classe e, onde fez sentido, agrupados por método ou comportamento. As classes testadas foram:

- AuthRepository
- ProductsRepository
- LoginCubit
- ProductsCubit

Nos testes dos repositories, valido o tratamento das respostas da API e os parâmetros enviados nas requisições. Como estou mockando o Dio, o retorno de uma requisição pode ser o esperado mesmo que os parâmetros enviados estejam incorretos.

Nos testes dos Cubits, além das transições de estado, dei atenção aos cenários de concorrência que levantei durante o planejamento.

Os cenários considerados estão registrados nos documentos [008-Repository-Tests](docs/timeline/008-Repository-Tests.txt) e [010-Cubits-Tests](docs/timeline/010-Cubits-Tests.txt).

## Dependências

Utilizei três bibliotecas externas no projeto:

| Dependência | Justificativa |
|---|---|
| `flutter_bloc` | Trabalhar com estados imutáveis, observar as transições de estado através de streams e disponibilizar as dependências na árvore de widgets. |
| `dio` | Simplificar a comunicação com a API, aproveitando a conversão automática de JSON, a configuração das requisições e o tratamento dos diferentes tipos de falhas. |
| `mocktail` (dev) | Mockar as dependências das classes testadas sem precisar implementar os mocks manualmente ou utilizar geração de código. |

Para as demais necessidades, utilizei os recursos do próprio Flutter e Dart.

## Executando o projeto

Versão do Flutter testada: 3.38.6

Para executar o aplicativo:

```bash
flutter pub get
flutter run
```

Credenciais disponibilizadas:

- Username: `emilys`
- Password: `emilyspass`

Para executar os testes unitários:

```bash
flutter test
```

## Integração contínua

Também configurei um workflow no GitHub Actions pra executar a análise estática do código e os testes unitários automaticamente a cada push ou pull request na branch main.
