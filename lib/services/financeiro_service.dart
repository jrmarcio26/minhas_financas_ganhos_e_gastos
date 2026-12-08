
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

  List<String> categoriasDe(TipoMovimentacao tipo) {
    if (tipo == TipoMovimentacao.ganho) {
      return List.unmodifiable(_categoriasGanhos);
    }

    return List.unmodifiable(_categoriasGastos);
  }

  void adicionarCategoria(
    TipoMovimentacao tipo,
    String categoria,
  ) {
    final nome = categoria.trim();

    if (nome.isEmpty) {
      throw ArgumentError('O nome da categoria não pode ficar vazio.');
    }

    final categorias = tipo == TipoMovimentacao.ganho
        ? _categoriasGanhos
        : _categoriasGastos;

    final existe = categorias.any(
      (item) => item.toLowerCase() == nome.toLowerCase(),
    );

    if (existe) {
      throw ArgumentError('Essa categoria já existe.');
    }

    categorias.add(nome);
  }

  void removerCategoria(
    TipoMovimentacao tipo,
    String categoria,
  ) {
    final categorias = tipo == TipoMovimentacao.ganho
        ? _categoriasGanhos
        : _categoriasGastos;

    final categoriaEmUso = _movimentacoes.any(
      (movimentacao) =>
          movimentacao.tipo == tipo &&
          movimentacao.categoria == categoria,
    );

    if (categoriaEmUso) {
      throw StateError(
        'Não é possível excluir essa categoria, pois ela possui movimentações cadastradas.',
      );
    }

    final indice = categorias.indexWhere(
      (item) => item == categoria,
    );

    if (indice == -1) {
      throw ArgumentError('Categoria não encontrada.');
    }

    categorias.removeAt(indice);
  }

  void cadastrar({
    required String descricao,
    required double valor,
    required TipoMovimentacao tipo,
    required String categoria,
  }) {
    if (descricao.trim().isEmpty) {
      throw ArgumentError('A descrição não pode ficar vazia.');
    }

    if (!valor.isFinite || valor <= 0) {
      throw ArgumentError('O valor deve ser maior que zero.');
    }

    final categorias = tipo == TipoMovimentacao.ganho
        ? _categoriasGanhos
        : _categoriasGastos;

    if (!categorias.contains(categoria)) {
      throw ArgumentError('Categoria inválida.');
    }

    final movimentacao = Movimentacao(
      id: _proximoId,
      descricao: descricao.trim(),
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    _movimentacoes.add(movimentacao);
    _proximoId++;
  }

  List<Movimentacao> listar() {
    return List.unmodifiable(_movimentacoes);
  }

  List<Movimentacao> filtrarPorTipo(
    TipoMovimentacao tipo,
  ) {
    return _movimentacoes
        .where((item) => item.tipo == tipo)
        .toList();
  }

  List<Movimentacao> filtrarPorCategoria(
    String categoria,
  ) {
    return _movimentacoes
        .where((item) => item.categoria == categoria)
        .toList();
  }

  bool remover(int id) {
    final indice = _movimentacoes.indexWhere(
      (item) => item.id == id,
    );

    if (indice == -1) {
      return false;
    }

    _movimentacoes.removeAt(indice);
    return true;
  }

  ResumoFinanceiro calcularResumo() {
    double totalGanhos = 0;
    double totalGastos = 0;

    final Map<String, double> gastosPorCategoria = {};

    for (final movimentacao in _movimentacoes) {
      if (movimentacao.tipo == TipoMovimentacao.ganho) {
        totalGanhos += movimentacao.valor;
      } else {
        totalGastos += movimentacao.valor;

        gastosPorCategoria.update(
          movimentacao.categoria,
          (valorAtual) => valorAtual + movimentacao.valor,
          ifAbsent: () => movimentacao.valor,
        );
      }
    }

    return ResumoFinanceiro(
      totalGanhos: totalGanhos,
      totalGastos: totalGastos,
      saldo: totalGanhos - totalGastos,
      gastosPorCategoria: gastosPorCategoria,
    );
  }
}
