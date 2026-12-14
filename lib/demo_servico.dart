// lib/demo_servico.dart
// PONTO DE ENTRADA PROVISÓRIO — Marco 2.2 (camada de acesso a dados).
// Executar com:  flutter run -d chrome -t lib/demo_servico.dart
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/aluno.dart';
import 'services/database_service.dart';

// Matrícula usada na demonstração. Se já existir no banco (de uma execução
// anterior), troque o número ou apague o documento no Firebase Console.
const int matriculaDemo = 9001;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: TelaDemoServico(),
  ));
}

class TelaDemoServico extends StatefulWidget {
  const TelaDemoServico({super.key});

  @override
  State<TelaDemoServico> createState() => _TelaDemoServicoState();
}

class _TelaDemoServicoState extends State<TelaDemoServico> {
  // Cada linha registra o resultado de um passo da demonstração.
  final List<String> _log = [];
  bool _executando = false;

  void _registrar(String linha) {
    debugPrint(linha); // também aparece no terminal do VS Code
    setState(() => _log.add(linha));
  }

  Future<void> _executarDemo() async {
    setState(() {
      _executando = true;
      _log.clear();
    });

    // Duas chamadas ao construtor devolvem o MESMO objeto (Singleton).
    final servico = DatabaseService();
    _registrar('0. Singleton: DatabaseService() == DatabaseService() -> '
        '${identical(servico, DatabaseService())}');

    // 1. Criação do objeto.
    final aluno = Aluno(
      nome: 'Aluno Demo Serviço',
      id: matriculaDemo,
      anoLetivo: DateTime.now().year,
      nota1: 8.0,
      nota2: 6.0,
    );
    _registrar('1. Objeto criado: ${aluno.toMap()}');

    // 2. Gravação.
    try {
      await servico.salvarAluno(aluno);
      _registrar('2. salvarAluno(): gravado com sucesso (documento $matriculaDemo).');
    } catch (e) {
      _registrar('2. salvarAluno() falhou: $e');
    }

    // 3 e 4. Consulta e conferência.
    try {
      final lista = await servico.listarAlunos();
      _registrar('3. listarAlunos(): ${lista.length} registro(s) retornado(s).');
      final encontrado = lista.where((a) => a.id == matriculaDemo).toList();
      _registrar(encontrado.isNotEmpty
          ? '4. Aluno $matriculaDemo ENCONTRADO na lista: '
              '${encontrado.first.nome}, média ${encontrado.first.media.toStringAsFixed(1)}'
          : '4. Aluno $matriculaDemo NÃO encontrado na lista.');
    } catch (e) {
      _registrar('3. listarAlunos() falhou: $e');
    }

    // 5. Tentativa de duplicação: deve ser recusada pela transação.
    try {
      await servico.salvarAluno(aluno);
      _registrar('5. ERRO: a matrícula duplicada foi aceita!');
    } on StateError catch (e) {
      _registrar('5. Duplicidade bloqueada pela transação: ${e.message}');
    } catch (e) {
      _registrar('5. Falha inesperada: $e');
    }

    setState(() => _executando = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Marco 2.2 — Demonstração do DatabaseService')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton.icon(
              onPressed: _executando ? null : _executarDemo,
              icon: const Icon(Icons.play_arrow),
              label: Text(_executando ? 'Executando...' : 'Executar demonstração'),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                children: _log
                    .map((l) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: SelectableText(l,
                              style: const TextStyle(fontFamily: 'monospace')),
                        ))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}