// ignore_for_file: avoid_print
// tool/demo_aluno.dart
// DEMONSTRAÇÃO — Marco 2.1 (modelagem com POO).
// Executar no terminal, na pasta do projeto:  dart run tool/demo_aluno.dart
// Não acessa o Firebase: usa apenas a classe Aluno.
import 'package:app_uesb_academico/models/aluno.dart';

void main() {
  final anoAtual = DateTime.now().year;

  // 1. Criação do objeto com os dados pedidos no marco.
  final maria = Aluno(
    nome: 'Maria',
    id: 1234,
    anoLetivo: anoAtual,
    nota1: 8.0,
    nota2: 6.0,
  );
  print('1. Objeto criado: ${maria.nome}, matrícula ${maria.id}, '
      'ano ${maria.ano}');

  // 2. Média calculada pelo getter (esperado: 7.0).
  print('2. Média: ${maria.media}');

  // 3. Conversão do objeto para Map (formato de documento do Firestore).
  final mapa = maria.toMap();
  print('3. toMap(): $mapa');

  // 4. Reconstrução do objeto a partir do Map (construtor factory).
  final copia = Aluno.fromMap(mapa);
  print('4. fromMap(): ${copia.nome}, matrícula ${copia.id}, ano ${copia.ano}, '
      'notas ${copia.nota1} e ${copia.nota2}, média ${copia.media}');
  print('   É outro objeto? ${!identical(maria, copia)}');

  // 5. Validações: cada setter lança ArgumentError com dados inválidos.
  print('5. Validações:');
  _tentar('matrícula 0', () => Aluno(nome: 'Maria', id: 0, anoLetivo: anoAtual));
  _tentar('matrícula -5',
      () => Aluno(nome: 'Maria', id: -5, anoLetivo: anoAtual));
  _tentar('ano letivo 2010',
      () => Aluno(nome: 'Maria', id: 1234, anoLetivo: 2010));
  _tentar('ano letivo ${anoAtual + 5}',
      () => Aluno(nome: 'Maria', id: 1234, anoLetivo: anoAtual + 5));
  _tentar('nota 11', () => Aluno(nome: 'Maria', id: 1234, anoLetivo: anoAtual, nota1: 11));

  // A validação também vale depois de criado o objeto (setter).
  _tentar('alterar id para -1 depois de criado', () => maria.id = -1);
  print('   O id continua ${maria.id} (o valor inválido não foi gravado).');
}

// Executa a ação e mostra se a classe aceitou ou recusou os dados.
void _tentar(String descricao, void Function() acao) {
  try {
    acao();
    print('   - $descricao: ACEITO (não deveria!)');
  } on ArgumentError catch (e) {
    print('   - $descricao: RECUSADO -> ${e.message}');
  }
}