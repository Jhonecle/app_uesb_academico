// lib/services/database_service.dart
// Importa as classes necessárias para consultar e gravar dados no Cloud Firestore.
import 'package:cloud_firestore/cloud_firestore.dart';
// Importa a classe Aluno para converter documentos em objetos Dart e vice-versa.
import '../models/aluno.dart';

// Serviço que concentra o acesso ao banco, separando persistência da interface.
class DatabaseService {
  // Cria uma única instância do serviço durante a execução (padrão Singleton).
  static final DatabaseService _instancia = DatabaseService._interno();
  // Obtém a instância padrão do cliente Firestore já inicializado no main.dart.
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Construtor privado: impede que outras classes criem instâncias diretamente.
  DatabaseService._interno();

  // O construtor factory sempre devolve a instância única criada acima.
  factory DatabaseService() => _instancia;

  // Getter que referencia a coleção 'alunos'; cada documento contém campos em formato Map.
  CollectionReference<Map<String, dynamic>> get _alunosRef =>
      _firestore.collection('alunos');

  // Método assíncrono que grava um aluno; Future<void> indica que não retorna um valor.
  Future<void> salvarAluno(Aluno aluno) async {
    // Usa a matrícula convertida para texto como ID do documento no Firestore.
    final documento = _alunosRef.doc(aluno.id.toString());

    try {
      // Inicia uma transação para consultar e gravar de forma coordenada.
      await _firestore.runTransaction((transacao) async {
        // Consulta se já existe um documento com a matrícula informada.
        final existente = await transacao.get(documento);

        // Se existir, interrompe o cadastro para evitar sobrescrever outro aluno.
        if (existente.exists) {
          throw StateError('Já existe um aluno com essa matrícula.');
        }

        // Se não existir, grava os dados do aluno convertidos para Map.
        transacao.set(documento, aluno.toMap());
      });
    } catch (e) {
      // Reenvia o erro de matrícula duplicada sem alterar seu tipo.
      if (e is StateError) rethrow;
      // Converte outras falhas em uma mensagem de erro mais descritiva.
      throw Exception('Falha ao gravar no Firestore: $e');
    }
  }

  // Consulta a coleção e devolve uma lista de objetos Aluno.
  Future<List<Aluno>> listarAlunos() async {
    try {
      // get() busca os documentos existentes neste momento; não mantém escuta em tempo real.
      final consulta = await _alunosRef.get();

      // Converte cada documento em um objeto Aluno.
      return consulta.docs.map((doc) => Aluno.fromMap(doc.data())).toList();
    } catch (e) {
      throw Exception('Falha ao consultar o Firestore: $e');
    }
  }
}