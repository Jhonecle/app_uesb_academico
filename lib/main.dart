// lib/main.dart
// Importa os componentes visuais Material (no Flutter 3.50 o template usa material_ui).
import 'package:material_ui/material_ui.dart';
// Importa o núcleo do Firebase para inicializar os serviços do projeto.
import 'package:firebase_core/firebase_core.dart';
// Importa as configurações geradas pelo FlutterFire para conectar ao projeto correto.
import 'firebase_options.dart';
// Importa a classe que representa os dados de um aluno.
import 'models/aluno.dart';
// Importa o serviço responsável pelas operações no Firestore.
import 'services/database_service.dart';

// Ponto de entrada do aplicativo; async permite aguardar tarefas assíncronas.
void main() async {
  // Prepara a ligação entre Flutter e plugins antes de inicializar o Firebase.
  WidgetsFlutterBinding.ensureInitialized();

  // Inicializa o Firebase com as opções da plataforma atual (Web).
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const AppAcademico());
}

// Widget raiz sem estado mutável: configura tema e tela inicial.
class AppAcademico extends StatelessWidget {
  const AppAcademico({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UESB Acadêmico',
      debugShowCheckedModeBanner: false,
      // Tema global com componentes Material 3.
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const TelaPrincipal(),
    );
  }
}

// StatefulWidget permite que a tela mude conforme os dados e ações do usuário.
class TelaPrincipal extends StatefulWidget {
  const TelaPrincipal({super.key});

  @override
  State<TelaPrincipal> createState() => _TelaPrincipalState();
}

class _TelaPrincipalState extends State<TelaPrincipal> {
  // Serviço (Singleton) que comunica a interface com o Firestore.
  final _dbService = DatabaseService();

  // Controladores dos campos do formulário.
  final _nomeController = TextEditingController();
  final _idController = TextEditingController();
  // Ano letivo já vem preenchido com o ano corrente (pode ser alterado).
  final _anoController =
      TextEditingController(text: DateTime.now().year.toString());
  final _nota1Controller = TextEditingController();
  final _nota2Controller = TextEditingController();

  List<Aluno> _listaAlunos = []; // linhas da tabela
  bool _carregando = false; // consulta em andamento
  bool _salvando = false; // gravação em andamento

  @override
  void initState() {
    super.initState();
    _atualizarLista(); // busca os registros ao abrir a tela
  }

  @override
  void dispose() {
    // Libera os controladores quando a tela é descartada.
    _nomeController.dispose();
    _idController.dispose();
    _anoController.dispose();
    _nota1Controller.dispose();
    _nota2Controller.dispose();
    super.dispose();
  }

  // Exibe uma mensagem temporária na parte inferior da tela.
  void _mensagem(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  // Busca os dados no Firestore e atualiza a tabela.
  Future<void> _atualizarLista() async {
    if (!mounted) return;
    setState(() => _carregando = true);
    try {
      // await libera a interface enquanto a consulta acontece na rede.
      final alunos = await _dbService.listarAlunos();
      if (!mounted) return;
      setState(() => _listaAlunos = alunos);
    } catch (e) {
      if (!mounted) return;
      _mensagem('Falha ao obter dados: $e');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  // Converte o texto em nota; aceita vírgula ou ponto.
  double? _lerNota(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '.'));

  // Valida os campos, cria o Aluno e solicita a gravação.
  Future<void> _cadastrar() async {
    if (_salvando) return;

    final nome = _nomeController.text.trim();
    final id = int.tryParse(_idController.text.trim());
    final ano = int.tryParse(_anoController.text.trim());
    final n1 = _lerNota(_nota1Controller);
    final n2 = _lerNota(_nota2Controller);

    // A interface só confere se os campos foram preenchidos com números.
    if (nome.isEmpty || id == null || ano == null || n1 == null || n2 == null) {
      _mensagem('Preencha nome, matrícula, ano letivo e as duas notas '
          'com valores numéricos.');
      return;
    }

    // As regras de negócio ficam na classe Aluno: os setters lançam
    // ArgumentError e a tela apenas mostra a mensagem.
    final Aluno novoAluno;
    try {
      novoAluno = Aluno(
        nome: nome,
        id: id,
        anoLetivo: ano,
        nota1: n1,
        nota2: n2,
      );
    } on ArgumentError catch (e) {
      _mensagem('Dados inválidos: ${e.message}');
      return;
    }

    setState(() => _salvando = true);
    try {
      await _dbService.salvarAluno(novoAluno);
      if (!mounted) return;

      _nomeController.clear();
      _idController.clear();
      _nota1Controller.clear();
      _nota2Controller.clear();
      _anoController.text = DateTime.now().year.toString();

      await _atualizarLista();
      if (!mounted) return;
      _mensagem('Aluno gravado com sucesso no Firebase!');
    } on StateError catch (e) {
      // Matrícula duplicada detectada pela transação do serviço.
      if (!mounted) return;
      _mensagem(e.message);
    } catch (e) {
      if (!mounted) return;
      _mensagem('Não foi possível cadastrar: $e');
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  // Cria um campo de texto com borda, evitando repetir a decoração.
  Widget _campo(
    TextEditingController controller,
    String rotulo, {
    TextInputType teclado = TextInputType.text,
    TextCapitalization capitalizacao = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      keyboardType: teclado,
      textCapitalization: capitalizacao,
      decoration: InputDecoration(
        labelText: rotulo,
        border: const OutlineInputBorder(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const decimal = TextInputType.numberWithOptions(decimal: true);

    return Scaffold(
      appBar: AppBar(
        title: const Text('UESB - Cadastro e Consulta de Alunos'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Card com o formulário de cadastro.
            Card(
              elevation: 3,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Formulário de Cadastro',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _campo(_idController, 'Matrícula / ID',
                              teclado: TextInputType.number),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _campo(_anoController, 'Ano letivo',
                              teclado: TextInputType.number),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _campo(_nomeController, 'Nome Completo',
                        capitalizacao: TextCapitalization.words),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _campo(_nota1Controller, 'Nota 1 (0 a 10)',
                              teclado: decimal),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _campo(_nota2Controller, 'Nota 2 (0 a 10)',
                              teclado: decimal),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Botão desabilitado (onPressed: null) enquanto salva.
                    ElevatedButton.icon(
                      onPressed: _salvando ? null : _cadastrar,
                      icon: const Icon(Icons.cloud_upload),
                      label: Text(
                          _salvando ? 'Salvando...' : 'Salvar no Firebase'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Flexible(
                  child: Text(
                    'Alunos Registrados no Firestore',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: _carregando ? null : _atualizarLista,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Atualizar tabela',
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_carregando)
              const Center(child: CircularProgressIndicator())
            else if (_listaAlunos.isEmpty)
              const Center(
                child: Text('Nenhum aluno registrado no banco de dados.'),
              )
            else
              // Rolagem horizontal para telas estreitas.
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columns: const [
                    DataColumn(label: Text('Matrícula')),
                    DataColumn(label: Text('Nome')),
                    DataColumn(label: Text('Ano')),
                    DataColumn(label: Text('Nota 1')),
                    DataColumn(label: Text('Nota 2')),
                    DataColumn(label: Text('Média Final')),
                  ],
                  rows: _listaAlunos.map((aluno) {
                    return DataRow(
                      cells: [
                        DataCell(Text(aluno.id.toString())),
                        DataCell(Text(aluno.nome)),
                        DataCell(Text(aluno.ano.toString())),
                        DataCell(Text(aluno.nota1.toStringAsFixed(1))),
                        DataCell(Text(aluno.nota2.toStringAsFixed(1))),
                        DataCell(
                          Text(
                            aluno.media.toStringAsFixed(1),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: aluno.media >= 7
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
