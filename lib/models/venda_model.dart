class VendaModel {
  const VendaModel({
    this.localId,
    this.id,
    required this.clienteId,
    this.clienteNome,
    required this.dataVenda,
    required this.valorTotal,
    this.valorBruto,
    this.valorEntrada = 0,
    this.desconto = 0,
    this.taxaMeioPagamento = 0,
    this.valorLiquidoRepasse,
    this.dataPrevistaRepasse,
    this.regraVersao,
    required this.tipoPagamento,
    this.observacoes = '',
    this.status = 'concluida',
    this.editadaEm,
    this.canceladaEm,
    this.motivoCancelamento,
    this.legacyId,
  });

  final String? localId;
  final String? id;
  final String clienteId;
  final String? clienteNome;
  final DateTime dataVenda;
  final double valorTotal;
  final double? valorBruto;
  final double valorEntrada;
  final double desconto;
  final double taxaMeioPagamento;
  final double? valorLiquidoRepasse;
  final DateTime? dataPrevistaRepasse;
  final int? regraVersao;
  final String tipoPagamento;
  final String observacoes;
  final String status;
  final DateTime? editadaEm;
  final DateTime? canceladaEm;
  final String? motivoCancelamento;
  final int? legacyId;

  factory VendaModel.fromMap(Map<String, dynamic> map) {
    return VendaModel(
      localId: map['local_id']?.toString(),
      id: map['id']?.toString(),
      clienteId: map['cliente_local_id']?.toString() ??
          map['cliente_id']?.toString() ??
          '',
      clienteNome: map['cliente_nome']?.toString(),
      dataVenda: DateTime.parse(map['data_venda'].toString()),
      valorTotal: (map['valor_total'] as num?)?.toDouble() ?? 0,
      valorBruto: (map['valor_bruto'] as num?)?.toDouble(),
      valorEntrada: (map['valor_entrada'] as num?)?.toDouble() ?? 0,
      desconto: (map['desconto'] as num?)?.toDouble() ?? 0,
      taxaMeioPagamento: (map['taxa_meio_pagamento'] as num?)?.toDouble() ?? 0,
      valorLiquidoRepasse: (map['valor_liquido_repasse'] as num?)?.toDouble(),
      dataPrevistaRepasse: map['data_prevista_repasse'] == null
          ? null
          : DateTime.tryParse(map['data_prevista_repasse'].toString()),
      regraVersao: (map['regra_versao'] as num?)?.toInt(),
      tipoPagamento: map['tipo_pagamento']?.toString() ?? '',
      observacoes: map['observacoes']?.toString() ?? '',
      status: map['status']?.toString() ?? 'concluida',
      editadaEm: map['editada_em'] == null
          ? null
          : DateTime.tryParse(map['editada_em'].toString()),
      canceladaEm: map['cancelada_em'] == null
          ? null
          : DateTime.tryParse(map['cancelada_em'].toString()),
      motivoCancelamento: map['motivo_cancelamento']?.toString(),
      legacyId: (map['legacy_id'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'cliente_id': clienteId,
      'data_venda': dataVenda.toIso8601String(),
      'valor_total': valorTotal,
      if (valorBruto != null) 'valor_bruto': valorBruto,
      'valor_entrada': valorEntrada,
      'desconto': desconto,
      'taxa_meio_pagamento': taxaMeioPagamento,
      if (valorLiquidoRepasse != null)
        'valor_liquido_repasse': valorLiquidoRepasse,
      if (dataPrevistaRepasse != null)
        'data_prevista_repasse': dataPrevistaRepasse!.toIso8601String(),
      if (regraVersao != null) 'regra_versao': regraVersao,
      'tipo_pagamento': tipoPagamento,
      'observacoes': observacoes,
      'status': status,
      if (editadaEm != null) 'editada_em': editadaEm!.toIso8601String(),
      if (canceladaEm != null) 'cancelada_em': canceladaEm!.toIso8601String(),
      if (motivoCancelamento != null) 'motivo_cancelamento': motivoCancelamento,
      'legacy_id': legacyId,
    };
  }
}
