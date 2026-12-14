
// lib/models/aluno.dart

// Classe abstrata que representa uma pessoa.
abstract class Pessoa {
  late int _id;
  String nome;

  Pessoa(this.nome);

  // Getter e setter do identificador.
  int get id => _id;

  set id(int novoId) {
    if (novoId > 0) {
      _id = novoId;
    } else {
      throw ArgumentError(
        'O identificador deve ser estritamente positivo.',
      );
    }
  }
}

// Mixin responsável pelo ano letivo.
mixin Ano {
  late int _ano;

  int get ano => _ano;

  set ano(int novoAno) {
    if (novoAno >= 2020 &&
        novoAno <= DateTime.now().year + 1) {
      _ano = novoAno;
    } else {
      throw ArgumentError(
        'Ano letivo inválido (deve estar entre 2020 e o próximo ano).',
      );
    }
  }
}

// Classe Aluno herda Pessoa e utiliza o mixin Ano.
class Aluno extends Pessoa with Ano {
  double _nota1;
  double _nota2;

  // Getter e setter da primeira nota.
  double get nota1 => _nota1;

  set nota1(double valor) {
    if (valor >= 0 && valor <= 10) {
      _nota1 = valor;
    } else {
      throw ArgumentError(
        'A nota 1 deve estar entre 0 e 10.',
      );
    }
  }

  // Getter e setter da segunda nota.
  double get nota2 => _nota2;

  set nota2(double valor) {
    if (valor >= 0 && valor <= 10) {
      _nota2 = valor;
    } else {
      throw ArgumentError(
        'A nota 2 deve estar entre 0 e 10.',
      );
    }
  }

  // Construtor da classe Aluno.
  Aluno({
    required String nome,
    required int id,
    required int anoLetivo,
    double nota1 = 0.0,
    double nota2 = 0.0,
  })  : _nota1 = 0.0,
        _nota2 = 0.0,
        super(nome) {
    this.id = id;
    ano = anoLetivo;
    this.nota1 = nota1;
    this.nota2 = nota2;
  }

  // Calcula a média das duas notas.
    double get media => (nota1 + nota2) / 2;

  // Converte o objeto Aluno em Map.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nome': nome,
      'ano': ano,
      'nota1': nota1,
      'nota2': nota2,
      'media': media,
    };
  }

  // Reconstrói um objeto Aluno a partir de um Map.
  factory Aluno.fromMap(Map<String, dynamic> map) {
    return Aluno(
      nome: map['nome'] as String? ?? 'Sem nome',
      id: (map['id'] as num?)?.toInt() ?? 1,
      anoLetivo:
          (map['ano'] as num?)?.toInt() ?? DateTime.now().year,
      nota1: (map['nota1'] as num?)?.toDouble() ?? 0.0,
      nota2: (map['nota2'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

