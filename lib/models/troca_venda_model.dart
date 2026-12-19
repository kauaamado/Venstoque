class TrocaItemModel {
  const TrocaItemModel({
    required this.tipo,
    required this.produtoId,
    this.produtoNome,
    required this.quantidade,
    required this.valorUnitario,
    required this.custoUnitarioSnapshot,
    this.condicao = 'bom_estado',
  });

  final String tipo; // 'devolvido' | 'novo'
  final String produtoId;
  final String? produtoNome;
  final int quantidade;
  final double valorUnitario;
  final double custoUnitarioSnapshot;
  final String condicao; // 'bom_estado' | 'avaria'

  factory TrocaItemModel.fromMap(Map<String, dynamic> map) {
    return TrocaItemModel(
      tipo: map['tipo']?.toString() ?? 'novo',
      produtoId: map['produto_id']?.toString() ?? '',
      produtoNome: map['produto_nome']?.toString(),
      quantidade: (map['quantidade'] as num?)?.toInt() ?? 0,
      valorUnitario: (map['valor_unitario'] as num?)?.toDouble() ?? 0,
      custoUnitarioSnapshot:
          (map['custo_unitario_snapshot'] as num?)?.toDouble() ?? 0,
      condicao: map['condicao']?.toString() ?? 'bom_estado',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'tipo': tipo,
      'produto_id': produtoId,
      if (produtoNome != null) 'produto_nome': produtoNome,
      'quantidade': quantidade,
      'valor_unitario': valorUnitario,
      'custo_unitario_snapshot': custoUnitarioSnapshot,
      'condicao': condicao,
    };
  }
}

class TrocaVendaModel {
  const TrocaVendaModel({
    this.localId,
    this.id,
    required this.vendaId,
    required this.valorDevolvido,
    required this.valorNovo,
    required this.diferenca,
    required this.tipoAcerto,
    this.formaPagamentoAcerto,
    required this.motivo,
    required this.idempotencyKey,
    this.itens = const [],
    required this.createdAt,
  });

  final String? localId;
  final String? id;
  final String vendaId;
  final double valorDevolvido;
  final double valorNovo;
  final double diferenca;
  final String tipoAcerto;
  final String? formaPagamentoAcerto;
  final String motivo;
  final String idempotencyKey;
  final List<TrocaItemModel> itens;
  final DateTime createdAt;

  factory TrocaVendaModel.fromMap(Map<String, dynamic> map) {
    final rawItens = map['itens'];
    final itensList = rawItens is List
        ? rawItens
            .whereType<Map>()
            .map((e) => TrocaItemModel.fromMap(Map<String, dynamic>.from(e)))
            .toList()
        : const <TrocaItemModel>[];

    return TrocaVendaModel(
      localId: map['local_id']?.toString(),
      id: map['id']?.toString(),
      vendaId: map['venda_id']?.toString() ?? '',
      valorDevolvido: (map['valor_devolvido'] as num?)?.toDouble() ?? 0,
      valorNovo: (map['valor_novo'] as num?)?.toDouble() ?? 0,
      diferenca: (map['diferenca'] as num?)?.toDouble() ?? 0,
      tipoAcerto: map['tipo_acerto']?.toString() ?? 'sem_diferenca',
      formaPagamentoAcerto: map['forma_pagamento_acerto']?.toString(),
      motivo: map['motivo']?.toString() ?? '',
      idempotencyKey: map['idempotency_key']?.toString() ?? '',
      itens: itensList,
      createdAt: map['created_at'] == null
          ? DateTime.now()
          : DateTime.parse(map['created_at'].toString()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'venda_id': vendaId,
      'valor_devolvido': valorDevolvido,
      'valor_novo': valorNovo,
      'diferenca': diferenca,
      'tipo_acerto': tipoAcerto,
      if (formaPagamentoAcerto != null)
        'forma_pagamento_acerto': formaPagamentoAcerto,
      'motivo': motivo,
      'idempotency_key': idempotencyKey,
      'itens': itens.map((e) => e.toMap()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}
