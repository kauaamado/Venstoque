import 'package:isar_community/isar.dart';

part 'troca_venda_model.g.dart';

@collection
class TrocaVendaLocal {
  Id id = Isar.autoIncrement;

  @Index()
  String? supabaseId;

  @Index()
  String? empresaId;

  @Index()
  int? vendaLocalId;

  @Index()
  String idempotencyKey = '';

  double valorDevolvido = 0;
  double valorNovo = 0;
  double diferenca = 0;
  String tipoAcerto = 'sem_diferenca';
  String? formaPagamentoAcerto;
  String motivo = '';
  String itensJson = '[]';
  DateTime createdAt = DateTime.now();
  bool syncPending = false;
}
