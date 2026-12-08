import '../models/movimentacao.dart';

class ResumoFinanceiro {
  final double totalGanhos;
  final double totalGastos;
  final double saldo;
  final Map<String, double> gastosPorCategoria;

  const ResumoFinanceiro({
    required this.totalGanhos,
    required this.totalGastos,
    required this.saldo,
    required this.gastosPorCategoria,
  });
}

class FinanceiroService {
  final List<Movimentacao> _movimentacoes = [];

  int _proximoId = 1;

  final List<String> _categoriasGanhos = [
    'Salário',
    'Trabalho Extra',
    'Vendas',
    'Rendimentos',
    'Presentes',
    'Outros',
  ];

  final List<String> _categoriasGastos = [
    'Alimentação',
    'Moradia',
    'Transporte',
    'Saúde',
    'Educação',
    'Lazer',
    'Cartão de Crédito',
    'Contas e Serviços',
    'Outros',
  ];

  // ==========================================
  // CONSULTAR CATEGORIAS
  // ==========================================

  List<String> categoriasDe(TipoMovimentacao tipo) {
    final lista = tipo == TipoMovimentacao.ganho
        ? _categoriasGanhos
        : _categoriasGastos;

    return List.unmodifiable(lista);
  }

  // ==========================================
  // ADICIONAR CATEGORIA
  // ==========================================

  bool adicionarCategoria(
    TipoMovimentacao tipo,
    String nome,
  ) {
    final categoria = nome.trim();

    if (categoria.isEmpty) return false;

    final lista = tipo == TipoMovimentacao.ganho
        ? _categoriasGanhos
        : _categoriasGastos;

    final existe = lista.any(
      (item) => item.toLowerCase() == categoria.toLowerCase(),
    );

    if (existe) return false;

    lista.add(categoria);

    return true;
  }

  // ==========================================
  // EXCLUIR CATEGORIA
  // ==========================================

  bool removerCategoria(
    TipoMovimentacao tipo,
    String nome,
  ) {
    final lista = tipo == TipoMovimentacao.ganho
        ? _categoriasGanhos
        : _categoriasGastos;

    final categoria = lista.where(
      (item) => item.toLowerCase() == nome.toLowerCase(),
    ).firstOrNull;

    if (categoria == null) return false;

    // Não permite excluir categoria que possui registros.
    final estaEmUso = _movimentacoes.any(
      (item) =>
          item.tipo == tipo &&
          item.categoria.toLowerCase() == categoria.toLowerCase(),
    );

    if (estaEmUso) return false;

    lista.remove(categoria);

    return true;
  }

  // ==========================================
  // CADASTRAR MOVIMENTAÇÃO
  // ==========================================

  Movimentacao cadastrar({
    required double valor,
    required String descricao,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError(
        'O valor deve ser positivo e finito.',
      );
    }

    if (descricao.trim().isEmpty ||
        categoria.trim().isEmpty) {
      throw ArgumentError(
        'Descrição e categoria são obrigatórias.',
      );
    }

    final categorias = categoriasDe(tipo);

    final categoriaValida = categorias.any(
      (item) => item.toLowerCase() == categoria.trim().toLowerCase(),
    );

    if (!categoriaValida) {
      throw ArgumentError('Categoria não cadastrada.');
    }

    final movimentacao = Movimentacao(
      id: _proximoId++,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: categoria.trim(),
    );

    _movimentacoes.add(movimentacao);

    return movimentacao;
  }

  // ==========================================
  // CONSULTAR MOVIMENTAÇÕES
  // ==========================================

  List<Movimentacao> listar() {
    return List.unmodifiable(_movimentacoes);
  }

  // ==========================================
  // FILTRAR POR TIPO
  // ==========================================

  List<Movimentacao> filtrarPorTipo(
    TipoMovimentacao tipo,
  ) {
    return _movimentacoes
        .where((item) => item.tipo == tipo)
        .toList();
  }

  // ==========================================
  // FILTRAR POR CATEGORIA
  // ==========================================

  List<Movimentacao> filtrarPorCategoria(
    String categoria,
  ) {
    return _movimentacoes
        .where(
          (item) =>
              item.categoria.toLowerCase() ==
              categoria.trim().toLowerCase(),
        )
        .toList();
  }

  // ==========================================
  // REMOVER MOVIMENTAÇÃO
  // ==========================================

  bool remover(int id) {
    final indice = _movimentacoes.indexWhere(
      (item) => item.id == id,
    );

    if (indice == -1) return false;

    _movimentacoes.removeAt(indice);

    return true;
  }

  // ==========================================
  // RESUMO FINANCEIRO
  // ==========================================

  ResumoFinanceiro calcularResumo() {
    double ganhos = 0;
    double gastos = 0;

    final Map<String, double> porCategoria = {};

    for (final item in _movimentacoes) {
      if (item.tipo == TipoMovimentacao.ganho) {
        ganhos += item.valor;
      } else {
        gastos += item.valor;

        porCategoria.update(
          item.categoria,
          (atual) => atual + item.valor,
          ifAbsent: () => item.valor,
        );
      }
    }

    return ResumoFinanceiro(
      totalGanhos: ganhos,
      totalGastos: gastos,
      saldo: ganhos - gastos,
      gastosPorCategoria: porCategoria,
    );
  }
}
