
import 'dart:io';

import 'package:minhas_financas_ganhos_e_gastos/models/movimentacao.dart';
import 'package:minhas_financas_ganhos_e_gastos/services/financeiro_service.dart';

final FinanceiroService financeiro = FinanceiroService();

Future<void> main() async {
  String opcao;

  do {
    exibirMenu();

    stdout.write('Escolha uma opção: ');
    opcao = stdin.readLineSync() ?? '';

    switch (opcao) {
      case '1':
        cadastrarMovimentacao(TipoMovimentacao.ganho);
        break;

      case '2':
        cadastrarMovimentacao(TipoMovimentacao.gasto);
        break;

      case '3':
        consultarMovimentacoes();
        break;

      case '4':
        filtrarMovimentacoes();
        break;

      case '5':
        removerMovimentacao();
        break;

      case '6':
        gerenciarCategorias();
        break;

      case '7':
        await exibirResumoFinanceiro();
        break;

      case '0':
        print('\nEncerrando o programa...');
        break;

      default:
        print('\nOpção inválida. Tente novamente.');
    }
  } while (opcao != '0');
}

// ==========================================
// MENU PRINCIPAL
// ==========================================

void exibirMenu() {
  print('\n======================================');
  print('     MINHAS FINANÇAS: GANHOS E GASTOS');
  print('======================================');
  print('[1] Cadastrar Ganho');
  print('[2] Cadastrar Gasto');
  print('[3] Consultar Movimentações');
  print('[4] Filtrar Movimentações');
  print('[5] Remover Movimentação');
  print('[6] Gerenciar Categorias');
  print('[7] Resumo Financeiro');
  print('[0] Sair');
  print('======================================');
}

// ==========================================
// CADASTRAR GANHOS E GASTOS
// ==========================================

void cadastrarMovimentacao(TipoMovimentacao tipo) {
  final nomeTipo =
      tipo == TipoMovimentacao.ganho ? 'GANHO' : 'GASTO';

  print('\n========== CADASTRAR $nomeTipo ==========');

  final valor = lerValor();

  stdout.write('Descrição: ');
  final descricao = stdin.readLineSync() ?? '';

  final categoria = selecionarCategoria(tipo);

  if (categoria == null) {
    print('Cadastro cancelado.');
    return;
  }

  try {
    financeiro.cadastrar(
      descricao: descricao,
      valor: valor,
      tipo: tipo,
      categoria: categoria,
    );

    print('\n$nomeTipo cadastrado com sucesso!');
  } catch (erro) {
    print('\nErro ao cadastrar: $erro');
  }
}

double lerValor() {
  while (true) {
    stdout.write('Valor (R\$): ');

    final entrada = stdin.readLineSync() ?? '';

    final valor = double.tryParse(
      entrada.trim().replaceAll(',', '.'),
    );

    if (valor != null && valor.isFinite && valor > 0) {
      return valor;
    }

    print('Valor inválido. Digite um número maior que zero.');
  }
}

String? selecionarCategoria(TipoMovimentacao tipo) {
  final categorias = financeiro.categoriasDe(tipo);

  print('\nCategorias disponíveis:');

  for (int i = 0; i < categorias.length; i++) {
    print('[${i + 1}] ${categorias[i]}');
  }

  print('[0] Cancelar');

  while (true) {
    stdout.write('Escolha a categoria: ');
    final entrada = stdin.readLineSync() ?? '';

    final opcao = int.tryParse(entrada);

    if (opcao == 0) {
      return null;
    }

    if (opcao != null &&
        opcao >= 1 &&
        opcao <= categorias.length) {
      return categorias[opcao - 1];
    }

    print('Opção inválida.');
  }
}

// ==========================================
// CONSULTAR MOVIMENTAÇÕES
// ==========================================

void consultarMovimentacoes() {
  print('\n========== MOVIMENTAÇÕES ==========');

  final movimentacoes = financeiro.listar();

  if (movimentacoes.isEmpty) {
    print('Nenhuma movimentação cadastrada.');
    return;
  }

  for (final item in movimentacoes) {
    exibirMovimentacao(item);
  }
}

void exibirMovimentacao(Movimentacao item) {
  final tipo = item.tipo == TipoMovimentacao.ganho
      ? 'GANHO'
      : 'GASTO';

  print('--------------------------------------');
  print('ID: ${item.id}');
  print('Tipo: $tipo');
  print('Descrição: ${item.descricao}');
  print('Categoria: ${item.categoria}');
  print('Valor: ${formatarMoeda(item.valor)}');
}

// ==========================================
// FILTRAR MOVIMENTAÇÕES
// ==========================================

void filtrarMovimentacoes() {
  print('\n========== FILTRAR MOVIMENTAÇÕES ==========');
  print('[1] Mostrar Ganhos');
  print('[2] Mostrar Gastos');
  print('[3] Filtrar por Categoria');
  print('[4] Mostrar Todas');
  print('[0] Voltar');

  stdout.write('Escolha uma opção: ');
  final opcao = stdin.readLineSync() ?? '';

  List<Movimentacao> resultado;

  switch (opcao) {
    case '1':
      resultado = financeiro.filtrarPorTipo(
        TipoMovimentacao.ganho,
      );
      break;

    case '2':
      resultado = financeiro.filtrarPorTipo(
        TipoMovimentacao.gasto,
      );
      break;

    case '3':
      filtrarPorCategoria();
      return;

    case '4':
      resultado = financeiro.listar();
      break;

    case '0':
      return;

    default:
      print('Opção inválida.');
      return;
  }

  exibirResultadoFiltro(resultado);
}

void filtrarPorCategoria() {
  print('\n========== FILTRAR POR CATEGORIA ==========');

  print('[1] Categorias de Ganhos');
  print('[2] Categorias de Gastos');
  print('[0] Voltar');

  stdout.write('Escolha: ');
  final opcao = stdin.readLineSync() ?? '';

  TipoMovimentacao? tipo;

  if (opcao == '1') {
    tipo = TipoMovimentacao.ganho;
  } else if (opcao == '2') {
    tipo = TipoMovimentacao.gasto;
  } else if (opcao == '0') {
    return;
  } else {
    print('Opção inválida.');
    return;
  }

  final categoria = selecionarCategoria(tipo);

  if (categoria == null) {
    return;
  }

  final resultado = financeiro.filtrarPorCategoria(categoria);

  exibirResultadoFiltro(resultado);
}

void exibirResultadoFiltro(List<Movimentacao> resultado) {
  if (resultado.isEmpty) {
    print('\nNenhuma movimentação encontrada.');
    return;
  }

  print('\n========== RESULTADO DO FILTRO ==========');

  for (final item in resultado) {
    exibirMovimentacao(item);
  }
}

// ==========================================
// REMOVER MOVIMENTAÇÕES
// ==========================================

void removerMovimentacao() {
  print('\n========== REMOVER MOVIMENTAÇÃO ==========');
  print('[1] Remover Ganho');
  print('[2] Remover Gasto');
  print('[0] Voltar');

  stdout.write('Escolha: ');
  final opcao = stdin.readLineSync() ?? '';

  TipoMovimentacao? tipo;

  if (opcao == '1') {
    tipo = TipoMovimentacao.ganho;
  } else if (opcao == '2') {
    tipo = TipoMovimentacao.gasto;
  } else if (opcao == '0') {
    return;
  } else {
    print('Opção inválida.');
    return;
  }

  final movimentacoes = financeiro.filtrarPorTipo(tipo);

  if (movimentacoes.isEmpty) {
    print('Não há movimentações desse tipo.');
    return;
  }

  for (final item in movimentacoes) {
    exibirMovimentacao(item);
  }

  stdout.write('\nDigite o ID que deseja remover: ');
  final id = int.tryParse(stdin.readLineSync() ?? '');

  if (id == null) {
    print('ID inválido.');
    return;
  }

  final pertenceAoTipo = movimentacoes.any(
    (item) => item.id == id,
  );

  if (!pertenceAoTipo) {
    print('ID não encontrado nesse tipo de movimentação.');
    return;
  }

  stdout.write('Confirma a remoção? (s/n): ');
  final confirmacao = stdin.readLineSync()?.toLowerCase();

  if (confirmacao != 's') {
    print('Remoção cancelada.');
    return;
  }

  final removido = financeiro.remover(id);

  print(
    removido
        ? 'Movimentação removida com sucesso!'
        : 'Não foi possível remover a movimentação.',
  );
}

// ==========================================
// GERENCIAR CATEGORIAS
// ==========================================

void gerenciarCategorias() {
  print('\n========== GERENCIAR CATEGORIAS ==========');
  print('[1] Gerenciar Categorias de Ganhos');
  print('[2] Gerenciar Categorias de Gastos');
  print('[0] Voltar');

  stdout.write('Escolha: ');
  final opcao = stdin.readLineSync() ?? '';

  TipoMovimentacao? tipo;

  if (opcao == '1') {
    tipo = TipoMovimentacao.ganho;
  } else if (opcao == '2') {
    tipo = TipoMovimentacao.gasto;
  } else if (opcao == '0') {
    return;
  } else {
    print('Opção inválida.');
    return;
  }

  gerenciarCategoriaIndividual(tipo);
}

void gerenciarCategoriaIndividual(TipoMovimentacao tipo) {
  final nomeTipo =
      tipo == TipoMovimentacao.ganho ? 'GANHOS' : 'GASTOS';

  print('\n========== CATEGORIAS DE $nomeTipo ==========');

  final categorias = financeiro.categoriasDe(tipo);

  for (int i = 0; i < categorias.length; i++) {
    print('[${i + 1}] ${categorias[i]}');
  }

  print('\n[1] Adicionar Categoria');
  print('[2] Excluir Categoria');
  print('[0] Voltar');

  stdout.write('Escolha: ');
  final opcao = stdin.readLineSync() ?? '';

  if (opcao == '1') {
    adicionarCategoria(tipo);
  } else if (opcao == '2') {
    excluirCategoria(tipo);
  } else if (opcao == '0') {
    return;
  } else {
    print('Opção inválida.');
  }
}

void adicionarCategoria(TipoMovimentacao tipo) {
  stdout.write('\nDigite o nome da nova categoria: ');
  final nome = stdin.readLineSync() ?? '';

  try {
    financeiro.adicionarCategoria(tipo, nome);
    print('Categoria adicionada com sucesso!');
  } catch (erro) {
    print('Erro: $erro');
  }
}

void excluirCategoria(TipoMovimentacao tipo) {
  final categorias = financeiro.categoriasDe(tipo);

  if (categorias.isEmpty) {
    print('Não há categorias disponíveis.');
    return;
  }

  print('\nCategorias disponíveis:');

  for (int i = 0; i < categorias.length; i++) {
    print('[${i + 1}] ${categorias[i]}');
  }

  print('[0] Cancelar');

  stdout.write('Escolha a categoria que deseja excluir: ');
  final opcao = int.tryParse(stdin.readLineSync() ?? '');

  if (opcao == 0) {
    return;
  }

  if (opcao == null ||
      opcao < 1 ||
      opcao > categorias.length) {
    print('Opção inválida.');
    return;
  }

  final categoria = categorias[opcao - 1];

  stdout.write('Confirma a exclusão de "$categoria"? (s/n): ');
  final confirmacao = stdin.readLineSync()?.toLowerCase();

  if (confirmacao != 's') {
    print('Exclusão cancelada.');
    return;
  }

  try {
    financeiro.removerCategoria(tipo, categoria);
    print('Categoria excluída com sucesso!');
  } catch (erro) {
    print('Erro: $erro');
  }
}

// ==========================================
// RESUMO FINANCEIRO
// ==========================================

Future<void> exibirResumoFinanceiro() async {
  print('\n========== RESUMO FINANCEIRO ==========');
  print('Calculando resumo...');

  await Future.delayed(
    const Duration(seconds: 1),
  );

  final resumo = financeiro.calcularResumo();

  print('\nTotal de Ganhos: ${formatarMoeda(resumo.totalGanhos)}');
  print('Total de Gastos: ${formatarMoeda(resumo.totalGastos)}');

  print('--------------------------------------');

  print('Saldo: ${formatarMoeda(resumo.saldo)}');

  print('\n========== GASTOS POR CATEGORIA ==========');

  if (resumo.gastosPorCategoria.isEmpty) {
    print('Nenhum gasto cadastrado.');
  } else {
    resumo.gastosPorCategoria.forEach((categoria, valor) {
      print('$categoria: ${formatarMoeda(valor)}');
    });
  }
}

// ==========================================
// FORMATAR VALORES EM REAIS
// ==========================================

String formatarMoeda(double valor) {
  final partes = valor.toStringAsFixed(2).split('.');

  String inteiro = partes[0];
  final decimal = partes[1];

  final buffer = StringBuffer();

  for (int i = 0; i < inteiro.length; i++) {
    buffer.write(inteiro[i]);

    final posicaoRestante = inteiro.length - i - 1;

    if (posicaoRestante > 0 && posicaoRestante % 3 == 0) {
      buffer.write('.');
    }
  }

  return 'R\$ ${buffer.toString()},$decimal';
}

