import 'dart:io';

import 'package:minhas_financas_ganhos_e_gastos/models/movimentacao.dart';
import 'package:minhas_financas_ganhos_e_gastos/services/financeiro_service.dart';

final FinanceiroService financeiro = FinanceiroService();

Future<void> main() async {
  print('\n================================================');
  print('              MINHAS FINANÇAS');
  print('               GANHOS E GASTOS');
  print('================================================');
  print(' Bem-vindo! Cuide bem do seu dinheiro!');
  print('================================================');

  while (true) {
    try {
      exibirMenu();

      stdout.write('Escolha uma opção: ');
      final opcao = stdin.readLineSync()?.trim();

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
          await consultarResumo();
          break;

        case '8':
          await sugestaoAoMeuPerfil();
          break;

        case '0':
          print('\nObrigado por utilizar Minhas Finanças!');
          return;

        default:
          print('\nOpção inválida.');
      }
    } catch (erro) {
      print('\nErro na operação: $erro');
    }
  }
}

// ==========================================
// MENU PRINCIPAL
// ==========================================

void exibirMenu() {
  print('\n================================================');
  print('                 MENU PRINCIPAL');
  print('================================================');

  print('[1] Cadastrar Ganho');
  print('[2] Cadastrar Gasto');
  print('[3] Consultar Movimentações');
  print('[4] Filtrar Movimentações');
  print('[5] Remover Movimentação');
  print('[6] Gerenciar Categorias');
  print('[7] Resumo Financeiro');
  print('[8] Sugestões ao Meu Perfil');
  print('[0] Sair');

  print('================================================');
}

// ==========================================
// CADASTRAR GANHO OU GASTO
// ==========================================

void cadastrarMovimentacao(TipoMovimentacao tipo) {
  final nomeTipo =
      tipo == TipoMovimentacao.ganho ? 'GANHO' : 'GASTO';

  print('\n========== CADASTRAR $nomeTipo ==========');

  final valor = solicitarValor();

  final descricao = solicitarTexto(
    tipo == TipoMovimentacao.ganho
        ? 'Descrição do ganho: '
        : 'Descrição do gasto: ',
  );

  final categoria = selecionarCategoria(tipo);

  if (categoria == null) {
    print('Cadastro cancelado.');
    return;
  }

  final movimentacao = financeiro.cadastrar(
    valor: valor,
    descricao: descricao,
    tipo: tipo,
    categoria: categoria,
  );

  print('\n$nomeTipo cadastrado com sucesso!');
  print('ID: ${movimentacao.id}');
  print('Valor: ${formatarReais(movimentacao.valor)}');
  print('Descrição: ${movimentacao.descricao}');
  print('Categoria: ${movimentacao.categoria}');
}

// ==========================================
// VALIDAR VALOR
// ==========================================

double solicitarValor() {
  while (true) {
    stdout.write('Valor (R\$): ');

    final entrada = stdin.readLineSync()?.trim();

    if (entrada == null || entrada.isEmpty) {
      print('O valor não pode ficar vazio.');
      continue;
    }

    final semSimbolo = entrada
        .replaceAll('R\$', '')
        .replaceAll(' ', '');

    final normalizado = semSimbolo.contains(',')
        ? semSimbolo.replaceAll('.', '').replaceAll(',', '.')
        : semSimbolo;

    try {
      final valor = double.parse(normalizado);

      if (valor.isFinite && valor > 0) {
        return valor;
      }

      print('Digite um valor positivo e finito.');
    } on FormatException {
      print('Valor inválido. Exemplo: 150,50');
    }
  }
}

// ==========================================
// SOLICITAR TEXTO
// ==========================================

String solicitarTexto(String mensagem) {
  while (true) {
    stdout.write(mensagem);

    final texto = stdin.readLineSync()?.trim();

    if (texto != null && texto.isNotEmpty) {
      return texto;
    }

    print('Este campo não pode ficar vazio.');
  }
}

// ==========================================
// SELECIONAR CATEGORIA
// ==========================================

String? selecionarCategoria(TipoMovimentacao tipo) {
  while (true) {
    final categorias = financeiro.categoriasDe(tipo);

    print('\nSelecione a categoria:');

    for (var i = 0; i < categorias.length; i++) {
      print('[${i + 1}] ${categorias[i]}');
    }

    print('[${categorias.length + 1}] Adicionar Categoria');
    print('[0] Voltar');

    stdout.write('Escolha uma opção: ');

    final opcao = int.tryParse(
      stdin.readLineSync()?.trim() ?? '',
    );

    if (opcao == 0) return null;

    if (opcao == categorias.length + 1) {
      final novaCategoria = solicitarTexto(
        'Nome da nova categoria: ',
      );

      final adicionada = financeiro.adicionarCategoria(
        tipo,
        novaCategoria,
      );

      if (adicionada) {
        print('Categoria adicionada com sucesso!');
      } else {
        print('Essa categoria já existe.');
      }

      continue;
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
// GERENCIAR CATEGORIAS
// ==========================================

void gerenciarCategorias() {
  while (true) {
    print('\n========== GERENCIAR CATEGORIAS ==========');

    print('[1] Gerenciar categorias de Ganhos');
    print('[2] Gerenciar categorias de Gastos');
    print('[0] Voltar');

    stdout.write('Escolha uma opção: ');

    final opcao = stdin.readLineSync()?.trim();

    if (opcao == '0') return;

    late final TipoMovimentacao tipo;

    if (opcao == '1') {
      tipo = TipoMovimentacao.ganho;
    } else if (opcao == '2') {
      tipo = TipoMovimentacao.gasto;
    } else {
      print('Opção inválida.');
      continue;
    }

    gerenciarCategoriaTipo(tipo);
  }
}

void gerenciarCategoriaTipo(TipoMovimentacao tipo) {
  while (true) {
    final nomeTipo =
        tipo == TipoMovimentacao.ganho ? 'GANHOS' : 'GASTOS';

    print('\n========== CATEGORIAS DE $nomeTipo ==========');

    final categorias = financeiro.categoriasDe(tipo);

    if (categorias.isEmpty) {
      print('Nenhuma categoria cadastrada.');
    } else {
      for (var i = 0; i < categorias.length; i++) {
        print('[${i + 1}] ${categorias[i]}');
      }
    }

    print('\n[A] Adicionar categoria');
    print('[E] Excluir categoria');
    print('[0] Voltar');

    stdout.write('Escolha uma opção: ');

    final opcao = stdin.readLineSync()?.trim().toUpperCase();

    if (opcao == '0') return;

    if (opcao == 'A') {
      final nome = solicitarTexto('Nome da nova categoria: ');

      if (financeiro.adicionarCategoria(tipo, nome)) {
        print('Categoria "$nome" adicionada com sucesso!');
      } else {
        print('Categoria já existente ou nome inválido.');
      }
    } else if (opcao == 'E') {
      if (categorias.isEmpty) {
        print('Não há categorias para excluir.');
        continue;
      }

      stdout.write('Digite o número da categoria que deseja excluir: ');

      final numero = int.tryParse(
        stdin.readLineSync()?.trim() ?? '',
      );

      if (numero == null ||
          numero < 1 ||
          numero > categorias.length) {
        print('Número inválido.');
        continue;
      }

      final nome = categorias[numero - 1];

      if (financeiro.removerCategoria(tipo, nome)) {
        print('Categoria "$nome" excluída com sucesso!');
      } else {
        print(
          'Não foi possível excluir "$nome". '
          'Ela possui movimentações cadastradas.',
        );
      }
    } else {
      print('Opção inválida.');
    }
  }
}

// ==========================================
// CONSULTAR MOVIMENTAÇÕES
// ==========================================

void consultarMovimentacoes() {
  print('\n========== MOVIMENTAÇÕES CADASTRADAS ==========');

  final movimentacoes = financeiro.listar();

  if (movimentacoes.isEmpty) {
    print('Nenhuma movimentação cadastrada.');
    return;
  }

  for (final item in movimentacoes) {
    imprimirMovimentacao(item);
  }

  print('================================================');
}

void imprimirMovimentacao(Movimentacao item) {
  final tipo =
      item.tipo == TipoMovimentacao.ganho ? 'GANHO' : 'GASTO';

  print('------------------------------------------------');
  print('ID: ${item.id} | $tipo');
  print('Valor: ${formatarReais(item.valor)}');
  print('Descrição: ${item.descricao}');
  print('Categoria: ${item.categoria}');
}

void imprimirMovimentacaoResumida(Movimentacao item) {
  final tipo =
      item.tipo == TipoMovimentacao.ganho ? 'GANHO' : 'GASTO';

  print('------------------------------------------------');
  print('ID: ${item.id} | $tipo');
  print('Valor: ${formatarReais(item.valor)}');
  print('Categoria: ${item.categoria}');
}

// ==========================================
// FILTRAR MOVIMENTAÇÕES
// ==========================================

void filtrarMovimentacoes() {
  print('\n========== FILTRAR MOVIMENTAÇÕES ==========');

  print('[1] Por Ganho');
  print('[2] Por Gasto');
  print('[0] Voltar');

  stdout.write('Escolha uma opção: ');

  final opcao = stdin.readLineSync()?.trim();

  if (opcao == '0') return;

  late final TipoMovimentacao tipo;

  if (opcao == '1') {
    tipo = TipoMovimentacao.ganho;
  } else if (opcao == '2') {
    tipo = TipoMovimentacao.gasto;
  } else {
    print('Opção inválida.');
    return;
  }

  final categorias = financeiro.categoriasDe(tipo);
  final registros = financeiro.filtrarPorTipo(tipo);

  print('\n========== FILTRAR POR CATEGORIA ==========');

  for (var i = 0; i < categorias.length; i++) {
    print('[${i + 1}] ${categorias[i]}');
  }

  final opcaoCompleta = categorias.length + 1;

  print('[$opcaoCompleta] Movimentação Completa');
  print('[0] Voltar');

  stdout.write('Escolha uma opção: ');

  final escolha = int.tryParse(
    stdin.readLineSync()?.trim() ?? '',
  );

  if (escolha == 0) return;

  if (escolha == opcaoCompleta) {
    if (registros.isEmpty) {
      print('Nenhuma movimentação encontrada.');
    } else {
      for (final item in registros) {
        imprimirMovimentacao(item);
      }
    }

    return;
  }

  if (escolha == null ||
      escolha < 1 ||
      escolha > categorias.length) {
    print('Opção inválida.');
    return;
  }

  final categoria = categorias[escolha - 1];

  final resultado = financeiro
      .filtrarPorCategoria(categoria)
      .where((item) => item.tipo == tipo)
      .toList();

  if (resultado.isEmpty) {
    print('Nenhuma movimentação encontrada.');
  } else {
    for (final item in resultado) {
      imprimirMovimentacao(item);
    }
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

  stdout.write('Escolha uma opção: ');

  final opcao = stdin.readLineSync()?.trim();

  if (opcao == '0') return;

  late final TipoMovimentacao tipo;

  if (opcao == '1') {
    tipo = TipoMovimentacao.ganho;
  } else if (opcao == '2') {
    tipo = TipoMovimentacao.gasto;
  } else {
    print('Opção inválida.');
    return;
  }

  final movimentacoes = financeiro.filtrarPorTipo(tipo);

  if (movimentacoes.isEmpty) {
    print('Nenhuma movimentação disponível.');
    return;
  }

  print('\nMovimentações disponíveis:');

  for (final item in movimentacoes) {
    imprimirMovimentacaoResumida(item);
  }

  stdout.write('\nDigite o ID que deseja remover: ');

  final id = int.tryParse(
    stdin.readLineSync()?.trim() ?? '',
  );

  if (id == null || id <= 0) {
    print('ID inválido.');
    return;
  }

  final pertenceAoTipo = movimentacoes.any(
    (item) => item.id == id,
  );

  if (!pertenceAoTipo) {
    print('O ID não pertence ao tipo selecionado.');
    return;
  }

  if (financeiro.remover(id)) {
    print('Movimentação removida com sucesso!');
  } else {
    print('Movimentação não encontrada.');
  }
}

// ==========================================
// CARREGAR RESUMO ASSÍNCRONO
// ==========================================

Future<ResumoFinanceiro> carregarResumo() async {
  print('Carregando informações financeiras...');

  await Future.delayed(
    const Duration(seconds: 2),
  );

  return financeiro.calcularResumo();
}

// ==========================================
// RESUMO FINANCEIRO
// ==========================================

Future<void> consultarResumo() async {
  print('\n========== RESUMO FINANCEIRO ==========');

  final resumo = await carregarResumo();

  print('\nTotal de Ganhos: ${formatarReais(resumo.totalGanhos)}');

  print('Total de Gastos: ${formatarReais(resumo.totalGastos)}');

  print('------------------------------------------------');

  print('SALDO FINAL: ${formatarReais(resumo.saldo)}');

  print('\nGASTOS POR CATEGORIA');

  if (resumo.gastosPorCategoria.isEmpty) {
    print('Nenhum gasto cadastrado.');
  } else {
    resumo.gastosPorCategoria.forEach((categoria, valor) {
      print('$categoria: ${formatarReais(valor)}');
    });
  }

  print('================================================');
}

// ==========================================
// SUGESTÕES AO MEU PERFIL
// ==========================================

Future<void> sugestaoAoMeuPerfil() async {
  print('\n========== SUGESTÕES AO MEU PERFIL ==========');

  final resumo = await carregarResumo();

  print('\nTotal de Ganhos: ${formatarReais(resumo.totalGanhos)}');

  print('Total de Gastos: ${formatarReais(resumo.totalGastos)}');

  print('SALDO FINAL: ${formatarReais(resumo.saldo)}');

  print('------------------------------------------------');

  if (resumo.saldo >= 100) {
    final investimento = resumo.saldo * 0.30;
    final reserva = resumo.saldo * 0.20;

    print('Parabéns! Você possui um saldo positivo.');

    print(
      '30% para investimentos: ${formatarReais(investimento)}',
    );

    print(
      '20% para reserva de emergência: ${formatarReais(reserva)}',
    );

    print(
      '50% restantes: ${formatarReais(resumo.saldo * 0.50)}',
    );
  } else if (resumo.saldo >= 0) {
    print('Sugestão: procure economizar mais.');

    print('Tente também conseguir uma renda extra.');
  } else {
    print('Atenção! Seu saldo está negativo.');

    print('Procure economizar e evitar novos gastos não essenciais.');
  }

  print('================================================');
}

// ==========================================
// FORMATAR VALORES EM REAIS
// ==========================================

String formatarReais(double valor) {
  final partes = valor.abs().toStringAsFixed(2).split('.');

  final inteiro = partes[0];

  final buffer = StringBuffer();

  for (var i = 0; i < inteiro.length; i++) {
    buffer.write(inteiro[i]);

    final restantes = inteiro.length - i - 1;

    if (restantes > 0 && restantes % 3 == 0) {
      buffer.write('.');
    }
  }

  final sinal = valor < 0 ? '-' : '';

  return '${sinal}R\$ ${buffer.toString()},${partes[1]}';
}
