program ETEC_FIGHTERS2;
uses crt;

const
    NUM_PERSONAGENS = 4;
    NUM_ITENS = 4;
    MAX_ITENS = 6;
    MAX_POR_ITEM = 2;
    TONICO_CURA = 50;
    LIVRO_BONUS = 10;
    LIVRO_RODADAS = 3;
    VENENO_DANO = 8;
    VENENO_RODADAS = 5;
    CAFE_CURA = 10;
    CAFE_BONUS = 10;
    CAFE_RODADAS = 5;
    NAPOLEAO_DANO = 10;
    NAPOLEAO_RODADAS = 3;
    NAPOLEAO_PERDA = 50;
    ARENA_X_MIN = 1;
    ARENA_X_MAX = 78;
    ARENA_Y_MIN = 8;
    ARENA_Y_MAX = 16;
    P1_X = 12;
    P2_X = 62;
    SPRITE_Y = 9;
    nomes : array[1..NUM_PERSONAGENS] of string[12] = ('Pascal man', 'Coder man', 'Gold design', 'Iguana');
    nomes_itens : array[1..NUM_ITENS] of string[16] = ('Tonico', 'Livro', 'Pocao preguica', 'Cafe');
    PERSA : array[1..19, 1..4] of integer = (
        (6, 0, 1, 6), (8, 0, 1, 6), (10, 0, 1, 6),
        (4, 1, 2, 7), (7, 1, 4, 6),
        (7, 2, 2, 6), (9, 2, 3, 4),
        (3, 3, 6, 7), (9, 3, 3, 4),
        (1, 4, 2, 4), (3, 4, 7, 7), (11, 4, 1, 6),
        (2, 5, 1, 7), (4, 5, 1, 4), (5, 5, 2, 7), (9, 5, 2, 7),
        (1, 6, 2, 7), (5, 6, 2, 7), (9, 6, 2, 7)
    );

var
    tecla : char;
    sair : array[1..2] of boolean;
    primeira_passagem : integer;
    xp : array[1..4] of integer;
    yp : array[1..4] of integer;
    opcao : array[1..3] of integer;
    perso_nome : array[1..2] of string;
    selecionado : array[1..2] of boolean;
    p1_escolha, p2_escolha : integer;
    xb : array[1..2] of integer;
    yb : array[1..2] of integer;
    vida, poder, poder_total, vida_total : array[1..2] of integer;
    dano : integer;
    i, p : integer;
    nm_habilidades_p1 : array[1..4] of string;
    nm_habilidades_p2 : array[1..4] of string;
    comeco, adversario : integer;
    epoca : integer;
    codigo : array[1..NUM_ITENS] of integer;
    ix : array[1..NUM_ITENS] of integer;
    quantia_item1, quantia_item2 : array[1..4] of integer;
    modo_inv : array[1..2] of boolean;
    veneno, regen, livro_rod, cafe_rod, cafe_acum : array[1..2] of integer;
    napoleao_rod : array[1..2] of integer;
    napoleao_usado, napoleao_ativo : array[1..2] of boolean;
    paralisado_rod : array[1..2] of integer;
    buff, passou_buff, primeira_passada, pular_partida_oponente : array[1..2] of integer;
    chance, coder_man_vida_p : array[1..2] of integer;
    vez : integer;
    inicio_turno : boolean;

procedure arena_write(x, y : integer; s : string);
var
    idx, ini, col : integer;
    out_s : string;
begin
    if (y < ARENA_Y_MIN) or (y > ARENA_Y_MAX) then exit;
    out_s := '';
    ini := 0;
    for idx := 1 to length(s) do
    begin
        col := x + idx - 1;
        if (col >= ARENA_X_MIN) and (col <= ARENA_X_MAX) then
        begin
            if ini = 0 then ini := col;
            out_s := out_s + s[idx];
        end;
    end;
    if length(out_s) > 0 then
    begin
        gotoxy(ini, y);
        write(out_s);
    end;
end;

procedure perso_parado(x, y, cor, cor2, cor3, cor4 : integer);
begin
    textbackground(cor3);
    gotoxy(x, y);     write('  ');
    textbackground(cor);
    gotoxy(x, y + 1); write('  ');
    textbackground(cor2);
    gotoxy(x, y + 2); write('  '); gotoxy(x + 2, y + 2); write(' '); gotoxy(x - 1, y + 2); write(' ');
    gotoxy(x, y + 3); write('  '); textbackground(cor); gotoxy(x + 2, y + 3); write(' '); gotoxy(x - 1, y + 3); write(' ');
    textbackground(cor2);
    gotoxy(x, y + 4); write('  ');
    textbackground(cor4);
    gotoxy(x, y + 5); write(' '); gotoxy(x + 1, y + 5); write(' ');
    gotoxy(x, y + 6); write(' '); gotoxy(x + 1, y + 6); write(' ');
    textbackground(black);
end;

procedure pascal_man_parado;
begin
    perso_parado(xp[1], yp[1], 6, 10, 7, 9);
end;

procedure coder_man_parado;
begin
    perso_parado(xp[1], yp[1], 6, 4, 7, 1);
end;

procedure gold_design_parado;
begin
    perso_parado(xp[1], yp[1], 6, 7, 7, 1);
end;

procedure iguana_parado;
begin
    perso_parado(xp[1], yp[1], 6, 7, 0, 1);
end;

procedure desenhar_napoleao_sprite(x, y : integer);
begin
    textbackground(DarkGray);
    gotoxy(x + 1, y);     write('    ');
    gotoxy(x, y + 1);     write('      ');
    textbackground(Red);
    gotoxy(x - 1, y + 2); write('        ');
    textbackground(Blue);
    gotoxy(x, y + 3);     write('      ');
    textbackground(White);
    gotoxy(x, y + 4);     write('      ');
    textbackground(Brown);
    gotoxy(x + 1, y + 5); write('  '); gotoxy(x + 4, y + 5); write('  ');
    textbackground(black);
end;

procedure Criar_botao(x, y : integer; texto : string; ativado : boolean);
var
    efeito, efeito2 : string;
begin
    textbackground(black);
    gotoxy(x, y);
    if ativado then
    begin
        efeito := '<';
        efeito2 := '>';
        textcolor(red);
    end
    else
    begin
        efeito := '  ';
        efeito2 := '  ';
        textcolor(yellow);
    end;
    write(efeito, texto, efeito2);
end;

procedure letreiro(x, y, cor, cor2 : integer);
begin
    textbackground(cor);
    gotoxy(x, y);     write('   ');
    gotoxy(x, y + 1); write(' ');
    gotoxy(x, y + 2); write('   ');
    gotoxy(x, y + 3); write(' ');
    gotoxy(x, y + 4); write('   ');

    gotoxy(x + 4, y);     write('   ');
    gotoxy(x + 5, y + 1); write(' ');
    gotoxy(x + 5, y + 2); write(' ');
    gotoxy(x + 5, y + 3); write(' ');
    gotoxy(x + 5, y + 4); write(' ');

    gotoxy(x + 8, y);     write('   ');
    gotoxy(x + 8, y + 1); write(' ');
    gotoxy(x + 8, y + 2); write('   ');
    gotoxy(x + 8, y + 3); write(' ');
    gotoxy(x + 8, y + 4); write('   ');

    gotoxy(x + 12, y);     write('   ');
    gotoxy(x + 12, y + 1); write(' ');
    gotoxy(x + 12, y + 2); write(' ');
    gotoxy(x + 12, y + 3); write(' ');
    gotoxy(x + 12, y + 4); write('   ');

    textbackground(cor2);
    gotoxy(x + 16, y + 2); write('   ');
    textbackground(cor);

    gotoxy(x + 20, y);     write('   ');
    gotoxy(x + 20, y + 1); write(' ');
    gotoxy(x + 20, y + 2); write('  ');
    gotoxy(x + 20, y + 3); write(' ');
    gotoxy(x + 20, y + 4); write(' ');

    gotoxy(x + 24, y);     write(' ');
    gotoxy(x + 24, y + 1); write(' ');
    gotoxy(x + 24, y + 2); write(' ');
    gotoxy(x + 24, y + 3); write(' ');
    gotoxy(x + 24, y + 4); write(' ');

    gotoxy(x + 26, y);     write('    ');
    gotoxy(x + 26, y + 1); write(' ');
    gotoxy(x + 26, y + 2); write(' '); gotoxy(x + 28, y + 2); write('  ');
    gotoxy(x + 26, y + 3); write(' '); gotoxy(x + 29, y + 3); write(' ');
    gotoxy(x + 26, y + 4); write('    ');

    gotoxy(x + 31, y);     write(' '); gotoxy(x + 33, y); write(' ');
    gotoxy(x + 31, y + 1); write(' '); gotoxy(x + 33, y + 1); write(' ');
    gotoxy(x + 31, y + 2); write('   ');
    gotoxy(x + 31, y + 3); write(' '); gotoxy(x + 33, y + 3); write(' ');
    gotoxy(x + 31, y + 4); write(' '); gotoxy(x + 33, y + 4); write(' ');

    gotoxy(x + 35, y);     write('   ');
    gotoxy(x + 36, y + 1); write(' ');
    gotoxy(x + 36, y + 2); write(' ');
    gotoxy(x + 36, y + 3); write(' ');
    gotoxy(x + 36, y + 4); write(' ');

    gotoxy(x + 39, y);     write('   ');
    gotoxy(x + 39, y + 1); write(' ');
    gotoxy(x + 39, y + 2); write('   ');
    gotoxy(x + 39, y + 3); write(' ');
    gotoxy(x + 39, y + 4); write('   ');

    gotoxy(x + 43, y);     write('   ');
    gotoxy(x + 43, y + 1); write(' '); gotoxy(x + 45, y + 1); write(' ');
    gotoxy(x + 43, y + 2); write('   ');
    gotoxy(x + 43, y + 3); write(' '); gotoxy(x + 46, y + 3); write(' ');
    gotoxy(x + 43, y + 4); write(' '); gotoxy(x + 46, y + 4); write(' ');
    textbackground(black);
end;

procedure menu;
begin
    Criar_botao(35, 15, 'Jogar', opcao[1]=1);
    Criar_botao(35, 17, 'Personagem', opcao[1]=2);
    Criar_botao(35, 19, 'Inventario', opcao[1]=3);
    Criar_botao(35, 21, 'Sair', opcao[1]=4);

    gotoxy(52, 24);
    textcolor(yellow);
    write('Pressione ENTER PARA ENTRAR');

    textbackground(black);
    textcolor(darkgray);
    gotoxy(1, 25);
    write('Feito por: Guilherme Baltar e Manuella Brettas');

    if primeira_passagem = 0 then
    begin
        letreiro(18, 1, 14, 4);
        delay(100);
        letreiro(18, 1, 0, 0);
        letreiro(18, 2, 14, 4);
        delay(100);
        letreiro(18, 2, 0, 0);
        letreiro(18, 3, 14, 4);
        delay(100);
        letreiro(18, 3, 0, 0);
        letreiro(18, 4, 14, 4);
        delay(100);
        letreiro(18, 4, 0, 0);
        letreiro(18, 5, 14, 4);
    end
    else
    begin
        letreiro(18, 5, 14, 4);
    end;
end;

procedure barrinha(atual : integer);
var
    k, x : integer;
begin
    for k := 1 to NUM_ITENS do
    begin
        x := 8 + (k - 1) * 17;
        if k = atual then textcolor(lightcyan)
        else textcolor(yellow);
        gotoxy(x, 10);
        write(nomes_itens[k]);
        ix[k] := x;
    end;
end;

function total_itens(jogador : integer) : integer;
var
    k, soma : integer;
begin
    soma := 0;
    for k := 1 to NUM_ITENS do
    begin
        if jogador = 1 then soma := soma + quantia_item1[k]
        else soma := soma + quantia_item2[k];
    end;
    total_itens := soma;
end;

procedure mudar_quantia(jogador, item, delta : integer; var msg : string);
var
    atual : integer;
    nj, num : string;
begin
    if jogador = 1 then atual := quantia_item1[item]
    else atual := quantia_item2[item];

    if delta > 0 then
    begin
        if total_itens(jogador) >= MAX_ITENS then
        begin
            str(jogador, nj);
            str(MAX_ITENS, num);
            msg := 'P' + nj + ': limite de ' + num + ' itens atingido!';
            exit;
        end;
        if atual >= MAX_POR_ITEM then
        begin
            str(jogador, nj);
            str(MAX_POR_ITEM, num);
            msg := 'P' + nj + ': maximo de ' + num + ' por item!';
            exit;
        end;
    end
    else if atual <= 0 then exit;

    atual := atual + delta;
    if jogador = 1 then quantia_item1[item] := atual
    else quantia_item2[item] := atual;
end;

procedure desenhar_inventario(item : integer; ok1, ok2 : boolean; msg : string);
var
    k : integer;
begin
    textcolor(white);
    gotoxy(33, 3);
    write('INVENTARIO');
    barrinha(item);

    for k := 1 to NUM_ITENS do
    begin
        textcolor(lightcyan);
        gotoxy(ix[k], 12);
        write('P1: ', quantia_item1[k], '/', MAX_POR_ITEM);
        gotoxy(ix[k], 13);
        write('P2: ', quantia_item2[k], '/', MAX_POR_ITEM);
    end;

    gotoxy(ix[item], 15);
    if ok1 then textcolor(lightgreen) else textcolor(yellow);
    write('[P1]');

    gotoxy(ix[item], 17);
    if ok2 then textcolor(lightgreen) else textcolor(yellow);
    write('[P2]');

    textcolor(white);
    gotoxy(8, 19);
    write('P1: ', total_itens(1), '/', MAX_ITENS, ' itens escolhidos');
    gotoxy(8, 20);
    write('P2: ', total_itens(2), '/', MAX_ITENS, ' itens escolhidos');

    textcolor(lightred);
    gotoxy(8, 21);
    write(msg);

    textcolor(red);
    gotoxy(8, 22);
    write('P1: A/D = tirar/por   F = confirmar   G = cancelar');
    textcolor(yellow);
    gotoxy(8, 23);
    write('P2: <-/-> = tirar/por   ENTER = confirmar   BACKSPACE = cancelar');
    textcolor(white);
    gotoxy(8, 24);
    write('ESC = voltar ao menu');
end;

procedure Selecao_itens;
var
    item, passe, j, k, q : integer;
    ok1, ok2 : boolean;
    tecla : char;
    msg : string;
begin
    textbackground(black);
    item := 1;
    passe := 0;
    ok1 := False;
    ok2 := False;
    msg := '';
    while keypressed do readkey;

    repeat
        clrscr;
        desenhar_inventario(item, ok1, ok2, msg);
        msg := '';

        tecla := readkey;
        if tecla = #0 then
        begin
            tecla := readkey;
            case tecla of
                #75: if not ok2 then mudar_quantia(2, item, -1, msg);
                #77: if not ok2 then mudar_quantia(2, item, 1, msg);
            end;
        end
        else
        begin
            case UpCase(tecla) of
                'A': if not ok1 then mudar_quantia(1, item, -1, msg);
                'D': if not ok1 then mudar_quantia(1, item, 1, msg);
                'F': ok1 := True;
                'G': ok1 := False;
                #13: ok2 := True;
                #8 : ok2 := False;
                #27: passe := 2;
            end;
        end;

        if (passe = 0) and ok1 and ok2 then
        begin
            item := item + 1;
            ok1 := False;
            ok2 := False;
            if item > NUM_ITENS then passe := 1;
        end;
    until passe <> 0;

    if passe = 1 then
    begin
        clrscr;
        textcolor(white);
        gotoxy(8, 6);
        write('INVENTARIO PRONTO!');
        for j := 1 to 2 do
        begin
            if j = 1 then textcolor(red) else textcolor(yellow);
            gotoxy(8, 8 + j * 2);
            write('P', j, ' (', total_itens(j), '/', MAX_ITENS, '): ');
            for k := 1 to NUM_ITENS do
            begin
                if j = 1 then q := quantia_item1[k] else q := quantia_item2[k];
                if q > 0 then write(nomes_itens[k], ' x', q, '   ');
            end;
        end;
        textcolor(white);
        gotoxy(8, 15);
        write('Pressione qualquer tecla para voltar ao menu');
        while keypressed do readkey;
        readkey;
    end;
end;

procedure Desenhar_selecao(p1, p2 : integer; ok1, ok2 : boolean);
var
    i, x : integer;
    msg : string;
begin
    textcolor(white);
    gotoxy(30, 3);
    write('ESCOLHA SEUS LUTADORES!!!!!');

    for i := 1 to NUM_PERSONAGENS do
    begin
        x := 8 + (i - 1) * 17;
        textcolor(yellow);
        gotoxy(x, 10);
        write(nomes[i]);

        gotoxy(x, 12);
        if p1 = i then
        begin
            if ok1 then textcolor(lightgreen) else textcolor(red);
            write('[P1]');
        end
        else write('    ');

        gotoxy(x, 14);
        if p2 = i then
        begin
            if ok2 then textcolor(lightgreen) else textcolor(yellow);
            write('[P2]');
        end
        else write('    ');
    end;

    textcolor(red);
    gotoxy(8, 18);
    write('P1: A/D = mover F = confirmar G = cancelar');
    textcolor(yellow);
    gotoxy(8, 19);
    write('P2: <-/-> = mover ENTER = confirmar BACKSPACE = cancelar');

    if ok1 and ok2 then msg := 'Ambos prontos!'
    else if ok1 then msg := 'Aguardando o Jogador 2...'
    else if ok2 then msg := 'Aguardando o Jogador 1...'
    else msg := 'Cada jogador escolhe o seu lutador.';

    gotoxy(8, 21);
    write('                                                                ');
    textcolor(white);
    gotoxy(8, 21);
    write(msg);
end;

procedure Tela_personagens;
var
    p1, p2 : integer;
    ok1, ok2 : boolean;
    tecla : char;
begin
    textbackground(black);
    clrscr;
    p1 := p1_escolha;
    p2 := p2_escolha;
    if p1 < 1 then p1 := 1;
    if p2 < 1 then p2 := 2;
    ok1 := False;
    ok2 := False;

    while Keypressed do Readkey;

    repeat
        Desenhar_selecao(p1, p2, ok1, ok2);
        tecla := readkey;
        if tecla = #0 then
        begin
            tecla := readkey;
            case tecla of
                #75 : if not ok2 then Dec(p2);
                #77 : if not ok2 then Inc(p2);
            end;
        end
        else
        begin
            case UpCase(tecla) of
                'A' : if not ok1 then Dec(p1);
                'D' : if not ok1 then Inc(p1);
                'F' : ok1 := True;
                'G' : ok1 := False;
                #13 : ok2 := True;
                #8 : ok2 := False;
            end;
        end;
        if p1 < 1 then p1 := NUM_PERSONAGENS;
        if p1 > NUM_PERSONAGENS then p1 := 1;
        if p2 < 1 then p2 := NUM_PERSONAGENS;
        if p2 > NUM_PERSONAGENS then p2 := 1;
    until ok1 and ok2;

    p1_escolha := p1;
    p2_escolha := p2;
    Desenhar_selecao(p1, p2, ok1, ok2);
    textcolor(white);
    gotoxy(8, 23);
    write(nomes[p1], ' VS ', nomes[p2]);
    textcolor(yellow);
    gotoxy(8, 24);
    write('Pressione qualquer tecla para voltar ao menu');
    while Keypressed do readkey;
    readkey;
end;

procedure desenhar_barra(x, y, valor, maximo, cor : integer);
var
    k : integer;
begin
    gotoxy(x, y);
    for k := 1 to maximo do
    begin
        if k <= valor then textbackground(cor)
        else textbackground(lightgray);
        write(' ');
    end;
    textbackground(black);
end;

function texto_valor(valor, maximo : integer) : string;
var
    a, b : string;
begin
    if valor < 0 then valor := 0;
    str(valor, a);
    str(maximo, b);
    a := a + '/' + b;
    while length(a) < 7 do a := a + ' ';
    texto_valor := a;
end;

procedure barra_status(jogador, x, y : integer);
begin
    desenhar_barra(x, y, vida[jogador] div 10, vida_total[jogador] div 10, green);
    textcolor(white);
    gotoxy(x + vida_total[jogador] div 10 + 1, y);
    write(texto_valor(vida[jogador], vida_total[jogador]));

    desenhar_barra(x, y + 1, poder[jogador] div 10, poder_total[jogador] div 10, blue);
    textcolor(white);
    gotoxy(x + poder_total[jogador] div 10 + 1, y + 1);
    write(texto_valor(poder[jogador], poder_total[jogador]));
end;

procedure habilidades(nm_hab1, nm_hab2, nm_hab3, nm_hab4 : string);
begin
    if adversario = 1 then
    begin
        nm_habilidades_p1[1] := nm_hab1;
        nm_habilidades_p1[2] := nm_hab2;
        nm_habilidades_p1[3] := nm_hab3;
        nm_habilidades_p1[4] := nm_hab4;
    end;
    if adversario = 2 then
    begin
        nm_habilidades_p2[1] := nm_hab1;
        nm_habilidades_p2[2] := nm_hab2;
        nm_habilidades_p2[3] := nm_hab3;
        nm_habilidades_p2[4] := nm_hab4;
    end;
end;

procedure carregar_habilidades(personagem, jogador : integer);
begin
    case personagem of
        1: habilidades('write(r);', 'aura_tenebre', 'dup', 'end.');
        2: habilidades('!', 'coca', 'banco travado', 'site duro de derrubar');
        3:
        begin
            if napoleao_ativo[jogador] then
                habilidades('Pincel', 'Design', '---', '---')
            else if napoleao_usado[jogador] then
                habilidades('Pincel', 'Design', 'Napoleao[X]', 'Persas')
            else
                habilidades('Pincel', 'Design', 'Napoleao', 'Persas');
        end;
        4: habilidades('Chuva Provas', 'Iguana Mor', 'Olhar Fatal', 'Recuperacao');
    end;
end;

function inteiro_texto(n : integer) : string;
var
    s : string;
begin
    str(n, s);
    inteiro_texto := s;
end;

procedure mensagem(jogador : integer; texto : string; cor : integer);
var
    x, y, k : integer;
    apagar : string;
begin
    if jogador = 1 then
    begin
        x := 15;
        y := 24;
    end
    else
    begin
        x := 30;
        y := 8;
    end;
    if x + length(texto) > 79 then x := 79 - length(texto);
    if x < 1 then x := 1;
    textbackground(black);
    textcolor(cor);
    gotoxy(x, y);
    write(texto);
    delay(900);
    apagar := '';
    for k := 1 to length(texto) do apagar := apagar + ' ';
    gotoxy(x, y);
    write(apagar);
    while keypressed do readkey;
end;

function quantidade_item(jogador, item : integer) : integer;
begin
    if jogador = 1 then quantidade_item := quantia_item1[item]
    else quantidade_item := quantia_item2[item];
end;

function nome_item_botao(jogador, item : integer) : string;
begin
    nome_item_botao := nomes_itens[item] + ' [' + inteiro_texto(quantidade_item(jogador, item)) + ']';
end;

procedure limpar_botoes(x, y : integer);
var
    k : integer;
begin
    textbackground(black);
    for k := 0 to 3 do
    begin
        gotoxy(x, y + k);
        write('                                              ');
    end;
end;

procedure desenhar_botoes(x, y, sel : integer; n1, n2, n3, n4, n5, n6 : string);
begin
    Criar_botao(x,      y,     n1, sel = 1);
    Criar_botao(x + 20, y,     n2, sel = 2);
    Criar_botao(x,      y + 2, n3, sel = 3);
    Criar_botao(x + 20, y + 2, n4, sel = 4);
    Criar_botao(x,      y + 3, n5, sel = 5);
    Criar_botao(x + 20, y + 3, n6, sel = 6);
end;

procedure limpar_sprite(x, y : integer);
var
    r : integer;
begin
    textbackground(black);
    for r := 0 to 6 do
    begin
        gotoxy(x - 2, y + r);
        write('          ');
    end;
end;

procedure desenhar_sprite_jogador(jogador, escolha, x, y : integer);
begin
    limpar_sprite(x, y);
    xp[1] := x;
    yp[1] := y;
    if (escolha = 3) and napoleao_ativo[jogador] then
        desenhar_napoleao_sprite(x, y)
    else
    begin
        case escolha of
            1: pascal_man_parado;
            2: coder_man_parado;
            3: gold_design_parado;
            4: iguana_parado;
        end;
    end;
end;

procedure desenhar_efeitos(jogador, x, y : integer);
var
    s : string;
begin
    s := '';
    if veneno[jogador] > 0 then s := s + 'Ven:' + inteiro_texto(veneno[jogador]) + ' ';
    if regen[jogador] > 0 then s := s + 'Reg:' + inteiro_texto(regen[jogador]) + ' ';
    if livro_rod[jogador] > 0 then s := s + 'Liv:' + inteiro_texto(livro_rod[jogador]) + ' ';
    if cafe_rod[jogador] > 0 then s := s + 'Caf:' + inteiro_texto(cafe_rod[jogador]) + ' ';
    if buff[jogador] > 0 then s := s + 'Buff:+' + inteiro_texto(buff[jogador]) + ' ';
    if napoleao_ativo[jogador] then s := s + 'Nap:' + inteiro_texto(napoleao_rod[jogador]) + ' ';
    if paralisado_rod[jogador] > 0 then s := s + 'Par:' + inteiro_texto(paralisado_rod[jogador]) + ' ';
    while length(s) < 38 do s := s + ' ';
    textbackground(black);
    textcolor(lightmagenta);
    gotoxy(x, y);
    write(s);
end;

procedure hud(x, y : integer);
begin
    if adversario = 1 then
    begin
        carregar_habilidades(p1_escolha, 1);
        desenhar_sprite_jogador(1, p1_escolha, P1_X, SPRITE_Y);
    end
    else
    begin
        carregar_habilidades(p2_escolha, 2);
        desenhar_sprite_jogador(2, p2_escolha, P2_X, SPRITE_Y);
    end;

    limpar_botoes(x, y);
    if adversario = 1 then
    begin
        if modo_inv[1] then
            desenhar_botoes(x, y, opcao[2],
                nome_item_botao(1, 1), nome_item_botao(1, 2),
                nome_item_botao(1, 3), nome_item_botao(1, 4), 'Voltar', 'Skip')
        else
            desenhar_botoes(x, y, opcao[2],
                nm_habilidades_p1[1], nm_habilidades_p1[2],
                nm_habilidades_p1[3], nm_habilidades_p1[4], 'Inventario', 'Skip');
    end
    else
    begin
        if modo_inv[2] then
            desenhar_botoes(x, y, opcao[3],
                nome_item_botao(2, 1), nome_item_botao(2, 2),
                nome_item_botao(2, 3), nome_item_botao(2, 4), 'Voltar', 'Skip')
        else
            desenhar_botoes(x, y, opcao[3],
                nm_habilidades_p2[1], nm_habilidades_p2[2],
                nm_habilidades_p2[3], nm_habilidades_p2[4], 'Inventario', 'Skip');
    end;
end;

function custo_habilidade(personagem, habilidade, jogador : integer) : integer;
begin
    custo_habilidade := 0;
    case personagem of
        1: case habilidade of
               1: custo_habilidade := 30;
               2: custo_habilidade := 40;
               3: custo_habilidade := 40;
               4: custo_habilidade := 40;
           end;
        2: case habilidade of
               1: custo_habilidade := 30;
               2: custo_habilidade := 40;
               3: custo_habilidade := 40;
               4: custo_habilidade := 40;
           end;
        3:
        begin
            if napoleao_ativo[jogador] then
                custo_habilidade := 0
            else
                case habilidade of
                    1: custo_habilidade := 30;
                    2: custo_habilidade := 60;
                    3: custo_habilidade := 1;
                    4: custo_habilidade := 80;
                end;
        end;
        4: case habilidade of
               1: custo_habilidade := 30;
               2: custo_habilidade := 80;
               3: custo_habilidade := 50;
               4: custo_habilidade := 60;
           end;
    end;
end;

procedure erro_poder(jogador, custo : integer);
begin
    mensagem(jogador, 'Poder insuficiente! Precisa de ' + inteiro_texto(custo), lightred);
end;

function iniciar_rodada(j : integer) : integer;
var
    bonus : integer;
begin
    bonus := 0;

    if veneno[j] > 0 then
    begin
        vida[j] := vida[j] - VENENO_DANO;
        veneno[j] := veneno[j] - 1;
    end;

    if regen[j] > 0 then
    begin
        vida[j] := vida[j] + CAFE_CURA;
        if vida[j] > vida_total[j] then vida[j] := vida_total[j];
        regen[j] := regen[j] - 1;
    end;

    if livro_rod[j] > 0 then
    begin
        bonus := bonus + LIVRO_BONUS;
        livro_rod[j] := livro_rod[j] - 1;
    end;

    if cafe_rod[j] > 0 then
    begin
        cafe_acum[j] := cafe_acum[j] + CAFE_BONUS;
        cafe_rod[j] := cafe_rod[j] - 1;
    end
    else cafe_acum[j] := 0;
    bonus := bonus + cafe_acum[j];

    if napoleao_ativo[j] then
        bonus := bonus + NAPOLEAO_DANO;

    iniciar_rodada := bonus;
end;

procedure aplicar_item(j, item : integer);
var
    adv : integer;
begin
    if j = 1 then adv := 2 else adv := 1;

    if j = 1 then quantia_item1[item] := quantia_item1[item] - 1
    else quantia_item2[item] := quantia_item2[item] - 1;

    case item of
        1:
        begin
            vida[j] := vida[j] + TONICO_CURA;
            if vida[j] > vida_total[j] then vida[j] := vida_total[j];
            mensagem(j, 'Tonico: +' + inteiro_texto(TONICO_CURA) + ' de vida!', lightgreen);
        end;
        2:
        begin
            livro_rod[j] := LIVRO_RODADAS;
            mensagem(j, 'Livro: +' + inteiro_texto(LIVRO_BONUS) + ' de dano por ' +
                     inteiro_texto(LIVRO_RODADAS) + ' rodadas!', lightcyan);
        end;
        3:
        begin
            veneno[adv] := VENENO_RODADAS;
            mensagem(j, 'Pocao: veneno de ' + inteiro_texto(VENENO_DANO) + ' por ' +
                     inteiro_texto(VENENO_RODADAS) + ' rodadas em P' + inteiro_texto(adv) + '!', lightmagenta);
        end;
        4:
        begin
            if random(2) = 0 then
            begin
                regen[j] := CAFE_RODADAS;
                mensagem(j, 'Cafe: +' + inteiro_texto(CAFE_CURA) + ' de vida por ' +
                         inteiro_texto(CAFE_RODADAS) + ' rodadas!', lightgreen);
            end
            else
            begin
                cafe_rod[j] := CAFE_RODADAS;
                cafe_acum[j] := 0;
                mensagem(j, 'Cafe: dano +' + inteiro_texto(CAFE_BONUS) + ' acumulativo por ' +
                         inteiro_texto(CAFE_RODADAS) + ' rodadas!', yellow);
            end;
        end;
    end;
end;

procedure limpar_arena;
var
    r, c : integer;
    linha : string;
begin
    textbackground(black);
    linha := '';
    for c := ARENA_X_MIN to ARENA_X_MAX do linha := linha + ' ';
    for r := ARENA_Y_MIN to ARENA_Y_MAX do
    begin
        gotoxy(ARENA_X_MIN, r);
        write(linha);
    end;
    desenhar_sprite_jogador(1, p1_escolha, P1_X, SPRITE_Y);
    desenhar_sprite_jogador(2, p2_escolha, P2_X, SPRITE_Y);
end;

procedure atualizar_painel(j : integer);
begin
    adversario := j;
    if j = 1 then
    begin
        hud(15, 20);
        barra_status(1, 15, 17);
        desenhar_efeitos(1, 15, 19);
    end
    else
    begin
        hud(30, 1);
        barra_status(2, 50, 5);
        desenhar_efeitos(2, 30, 7);
    end;
end;

procedure restaurar_tela;
begin
    textbackground(black);
    limpar_arena;
    atualizar_painel(1);
    atualizar_painel(2);
    while keypressed do readkey;
end;

function espelho_char(c : char) : char;
begin
    case c of
        '/' : espelho_char := '\';
        '\' : espelho_char := '/';
        '(' : espelho_char := ')';
        ')' : espelho_char := '(';
        '<' : espelho_char := '>';
        '>' : espelho_char := '<';
        '[' : espelho_char := ']';
        ']' : espelho_char := '[';
    else
        espelho_char := c;
    end;
end;

function espelhar(s : string) : string;
var
    k : integer;
    r : string;
begin
    r := '';
    for k := length(s) downto 1 do r := r + espelho_char(s[k]);
    espelhar := r;
end;

{ desenho em ASCII que vira de lado junto com o atacante }
procedure arte(j, u, y : integer; s : string);
begin
    if j = 1 then arena_write(u, y, s)
    else arena_write(76 - u - length(s), y, espelhar(s));
end;

{ texto que nao pode ser invertido (so muda de posicao) }
procedure texto_arena(j, u, y : integer; s : string);
begin
    if j = 1 then arena_write(u, y, s)
    else arena_write(76 - u - length(s), y, s);
end;

{ retangulo de uma cor de fundo, w colunas de largura }
procedure bloco(j, u, y, w, cor : integer);
var
    k : integer;
    s : string;
begin
    s := '';
    for k := 1 to w do s := s + ' ';
    textbackground(cor);
    if j = 1 then arena_write(u, y, s)
    else arena_write(76 - u - w, y, s);
    textbackground(black);
end;

{ ---------------------------- GOLD DESIGN ---------------------------- }
procedure anim_pincel(j : integer);
var
    k : integer;
begin
    for k := 0 to 8 do
    begin
        limpar_arena;
        bloco(j, 16 + (40 * k) div 8, 12, 3, LightMagenta);
        delay(40);
    end;
    limpar_arena;
    bloco(j, 65, 10, 3, LightMagenta); delay(50);
    bloco(j, 63, 11, 3, LightMagenta); delay(50);
    bloco(j, 61, 12, 3, LightMagenta); delay(50);
    bloco(j, 59, 13, 3, LightMagenta); delay(300);
    bloco(j, 59, 10, 3, LightMagenta); delay(50);
    bloco(j, 61, 11, 3, LightMagenta); delay(50);
    bloco(j, 63, 12, 3, LightMagenta); delay(50);
    bloco(j, 65, 13, 3, LightMagenta); delay(300);
    restaurar_tela;
end;

procedure anim_design(j : integer);
var
    k : integer;
begin
    for k := 0 to 5 do
    begin
        limpar_arena;
        bloco(j, 16 + (36 * k) div 5, 12, 4, Blue);
        delay(40);
    end;
    for k := 1 to 5 do
    begin
        limpar_arena;
        textbackground(black);
        case k of
            1: begin
                   textcolor(green);
                   texto_arena(j, 57, 9,  '|----|----|');
                   texto_arena(j, 57, 10, '|    |    |');
                   texto_arena(j, 57, 11, '|    |    |');
                   texto_arena(j, 57, 12, '|    |----|');
                   texto_arena(j, 57, 13, '|    |    |');
                   texto_arena(j, 57, 14, '|----|----|');
               end;
            2: begin
                   textcolor(lightblue);
                   texto_arena(j, 57, 9,  '|--------|');
                   texto_arena(j, 57, 10, '|\      /|');
                   texto_arena(j, 57, 11, '|  \  /  |');
                   texto_arena(j, 57, 12, '|    \   |');
                   texto_arena(j, 57, 13, '|      \ |');
                   texto_arena(j, 57, 14, '|--------|');
               end;
            3: begin
                   textcolor(yellow);
                   texto_arena(j, 57, 9,  '|---------|');
                   texto_arena(j, 57, 10, '|_________|');
                   texto_arena(j, 57, 11, '|    |    |');
                   texto_arena(j, 57, 12, '|    |    |');
                   texto_arena(j, 57, 13, '|    |    |');
                   texto_arena(j, 57, 14, '|---------|');
               end;
            4: begin
                   textcolor(white);
                   texto_arena(j, 57, 9,  '|----|----|');
                   texto_arena(j, 57, 10, '|    |____|');
                   texto_arena(j, 57, 11, '|    |____|');
                   texto_arena(j, 57, 12, '|    |____|');
                   texto_arena(j, 57, 13, '|    |____|');
                   texto_arena(j, 57, 14, '|----|----|');
               end;
            5: begin
                   textcolor(LightMagenta);
                   texto_arena(j, 57, 9,  '|----|----|');
                   texto_arena(j, 57, 10, '|____|    |');
                   texto_arena(j, 57, 11, '|    |    |');
                   texto_arena(j, 57, 12, '|    |    |');
                   texto_arena(j, 57, 13, '|    |    |');
                   texto_arena(j, 57, 14, '|----|----|');
               end;
        end;
        delay(200);
    end;
    restaurar_tela;
end;

procedure anim_napoleao(j : integer);
var
    k, x : integer;
begin
    if j = 1 then x := P1_X else x := P2_X;
    for k := 1 to 8 do
    begin
        limpar_arena;
        if (k mod 2) = 0 then
        begin
            limpar_sprite(x, SPRITE_Y);
            desenhar_napoleao_sprite(x, SPRITE_Y);
        end;
        textbackground(black);
        textcolor(yellow);
        arena_write(x - 3, SPRITE_Y - 1, 'NAPOLEAO!');
        delay(130);
    end;
end;

{ soldado persa desenhado em blocos coloridos (tabela PERSA) }
procedure desenhar_persa(j, u, y : integer);
var
    r : integer;
begin
    for r := 1 to 19 do
        bloco(j, u + PERSA[r, 1], y + PERSA[r, 2], PERSA[r, 3], PERSA[r, 4]);
end;

procedure anim_persas(j : integer);
var
    k : integer;
begin
    for k := 0 to 8 do
    begin
        limpar_arena;
        desenhar_persa(j, 16 + (38 * k) div 8, SPRITE_Y);
        delay(60);
    end;
    delay(400);
    restaurar_tela;
end;

procedure anim_chuva_provas(j : integer);
var
    k, i, t, lin : integer;
begin
    for k := 0 to 14 do
    begin
        limpar_arena;
        textbackground(Blue);
        textcolor(White);
        for i := 0 to 2 do
        begin
            t := k - 2 * i;
            if t >= 0 then
            begin
                lin := 8 + t;
                if lin > 13 then lin := 13;
                texto_arena(j, 52 + 9 * i, lin,     '.-------.');
                texto_arena(j, 52 + 9 * i, lin + 1, '| NOTA 0|');
                texto_arena(j, 52 + 9 * i, lin + 2, '''-------''');
            end;
        end;
        textbackground(black);
        delay(70);
    end;
    restaurar_tela;
end;

procedure desenhar_iguana(j, u, y : integer);
begin
    arte(j, u + 2, y,     '  __');
    arte(j, u + 1, y + 1, ' /o \___');
    arte(j, u,     y + 2, '/ ^  ^   \___');
    arte(j, u + 1, y + 3, '\____   ____/');
    arte(j, u + 4, y + 4, '/  \___/  \');
end;

procedure anim_iguana_mor(j : integer);
var
    k, u : integer;
begin
    for k := 0 to 5 do
    begin
        limpar_arena;
        textbackground(black);
        textcolor(LightGreen);
        desenhar_iguana(j, 16 + (20 * k) div 5, SPRITE_Y);
        delay(70);
    end;
    u := 36;
    for k := 1 to 4 do
    begin
        limpar_arena;
        textbackground(black);
        textcolor(LightGreen);
        desenhar_iguana(j, u, SPRITE_Y);
        textcolor(Green);
        case k of
            1: arte(j, u + 13, SPRITE_Y + 2, '====---->');
            2: arte(j, u + 13, SPRITE_Y + 1, '\\====-->');
            3: arte(j, u + 13, SPRITE_Y + 3, '//====---->');
            4: begin
                   arte(j, u + 13, SPRITE_Y + 2, '=========>');
                   textcolor(LightRed);
                   texto_arena(j, u + 23, SPRITE_Y + 2, '*IMPACTO*');
               end;
        end;
        delay(120);
    end;
    restaurar_tela;
end;

procedure anim_olhar_fatal(j : integer);
var
    quadro, k, u, y : integer;
    feixe : string;
begin
    u := 51;
    y := 8;
    feixe := '';
    for k := 1 to 35 do feixe := feixe + '=';
    for quadro := 1 to 6 do
    begin
        limpar_arena;
        textbackground(black);
        if quadro >= 2 then
        begin
            textcolor(LightRed);
            texto_arena(j, 16, y + 4, feixe);
        end;
        textcolor(White);
        texto_arena(j, u, y,     '  .-----------------.  ');
        texto_arena(j, u, y + 1, ' /                   \ ');
        texto_arena(j, u, y + 2, '|    .-----------.    |');
        texto_arena(j, u, y + 3, '|   /             \   |');
        texto_arena(j, u, y + 4, '|   \             /   |');
        texto_arena(j, u, y + 5, '|    ''-----------''    |');
        texto_arena(j, u, y + 6, ' \                   / ');
        texto_arena(j, u, y + 7, '  ''-----------------''  ');

        if (quadro mod 2) = 0 then textcolor(LightRed) else textcolor(Red);
        texto_arena(j, u + 8, y + 3, ' ( O ) ');
        texto_arena(j, u + 8, y + 4, '  ***  ');
        delay(130);
    end;
    restaurar_tela;
end;

procedure anim_recuperacao(j : integer);
var
    quadro, u : integer;
begin
    u := 17;
    for quadro := 1 to 6 do
    begin
        limpar_arena;
        textbackground(black);
        if (quadro mod 2) = 0 then textcolor(LightGreen) else textcolor(Green);
        arte(j, u + 5, SPRITE_Y,     '  __');
        arte(j, u + 2, SPRITE_Y + 1, ' _/o \____');
        arte(j, u,     SPRITE_Y + 2, '/  ^  ^    \____>');
        arte(j, u,     SPRITE_Y + 3, '\___     ___/');
        arte(j, u + 3, SPRITE_Y + 4, '\_____/  \___/');
        arte(j, u + 5, SPRITE_Y + 5, '/ \      / \');

        textcolor(LightGreen);
        if (quadro mod 2) = 0 then
        begin
            texto_arena(j, 9,  SPRITE_Y + 1, '+');
            texto_arena(j, 16, SPRITE_Y + 1, '+');
            texto_arena(j, 9,  SPRITE_Y + 5, '+');
            texto_arena(j, 16, SPRITE_Y + 5, '+');
        end
        else
        begin
            texto_arena(j, 10, SPRITE_Y,     '+');
            texto_arena(j, 16, SPRITE_Y + 3, '+');
            texto_arena(j, 9,  SPRITE_Y + 4, '+');
            texto_arena(j, 15, SPRITE_Y + 6, '+');
        end;
        delay(130);
    end;
    restaurar_tela;
end;

procedure coder_man_exclamacao(j : integer);
var
    k, r, u : integer;
begin
    for k := 0 to 9 do
    begin
        limpar_arena;
        u := 16 + (44 * k) div 9;
        for r := 0 to 2 do bloco(j, u, SPRITE_Y + 1 + r, 2, Red);
        bloco(j, u, SPRITE_Y + 5, 2, Red);
        delay(30);
    end;
    for k := 1 to 6 do
    begin
        limpar_arena;
        if (k mod 2) = 1 then
            for r := 1 to 4 do bloco(j, P2_X, SPRITE_Y + r, 2, Red);
        delay(150);
    end;
    restaurar_tela;
end;

procedure coder_man_coca(j, lata : integer);
var
    k, u, h : integer;
begin
    if lata = 1 then
    begin
        for k := 0 to 12 do
        begin
            limpar_arena;
            u := 16 + (44 * k) div 12;
            h := (4 * k * (12 - k)) div 36;
            textbackground(Red);
            textcolor(White);
            texto_arena(j, u, 12 - h, 'CocaCola');
            textbackground(black);
            delay(40);
        end;
        textbackground(black);
        textcolor(LightRed);
        texto_arena(j, 62, 12, '~*~');
        delay(300);
    end
    else
    begin
        for k := 0 to 5 do
        begin
            limpar_arena;
            textbackground(black);
            textcolor(yellow);
            texto_arena(j, 16, 14 - k, '+10');
            delay(130);
        end;
    end;
    restaurar_tela;
end;

procedure coder_man_banco(j : integer);
var
    k, r, d : integer;
    s : string;
begin
    for k := 1 to 12 do
    begin
        limpar_arena;
        textbackground(black);
        textcolor(LightGreen);
        for r := 0 to 6 do
        begin
            s := '';
            for d := 1 to 4 do s := s + chr(48 + random(2));
            texto_arena(j, P2_X - 1, SPRITE_Y + r, s);
        end;
        delay(70);
    end;
    textbackground(Red);
    textcolor(White);
    texto_arena(j, 59, SPRITE_Y + 3, 'TRAVADO!');
    delay(700);
    restaurar_tela;
end;

procedure coder_man_escudo(j : integer);
var
    k, r, cor : integer;
begin
    for k := 1 to 6 do
    begin
        limpar_arena;
        if (k mod 2) = 1 then cor := Cyan else cor := LightCyan;
        bloco(j, P1_X - 2, SPRITE_Y - 1, 6, cor);
        bloco(j, P1_X - 2, SPRITE_Y + 7, 6, cor);
        for r := 0 to 6 do
        begin
            bloco(j, P1_X - 2, SPRITE_Y + r, 1, cor);
            bloco(j, P1_X + 3, SPRITE_Y + r, 1, cor);
        end;
        delay(120);
    end;
    restaurar_tela;
end;

procedure anim_pascal_man_write(j, nivel : integer);
var
    k : integer;
begin
    for k := 0 to 12 do
    begin
        limpar_arena;
        textbackground(black);
        textcolor(LightGreen);
        texto_arena(j, 16 + (36 * k) div 12, 12, 'write(r);');
        delay(35);
    end;
    for k := 1 to 3 do
    begin
        limpar_arena;
        textbackground(black);
        textcolor(Yellow);
        case k of
            1: texto_arena(j, 62, 12, '*');
            2: begin
                   texto_arena(j, 61, 11, '\|/');
                   texto_arena(j, 61, 12, '-*-');
                   texto_arena(j, 61, 13, '/|\');
               end;
            3: begin
                   texto_arena(j, 60, 10, '\ | /');
                   texto_arena(j, 60, 12, '--*--');
                   texto_arena(j, 60, 14, '/ | \');
               end;
        end;
        textcolor(LightRed);
        if nivel = 3 then texto_arena(j, 59, 8, 'CRITICO!')
        else if nivel = 2 then texto_arena(j, 60, 8, 'FORTE!');
        delay(120);
    end;
    restaurar_tela;
end;

procedure anim_pascal_man_aura(j : integer);
var
    k, n, u, yy : integer;
    runas : string;
begin
    runas := '^*~.';
    for k := 1 to 10 do
    begin
        limpar_arena;
        textbackground(black);
        for n := 1 to 16 do
        begin
            if random(2) = 0 then u := 6 + random(5) else u := 15 + random(5);
            yy := SPRITE_Y - 1 + random(8);
            if random(2) = 0 then textcolor(LightMagenta) else textcolor(DarkGray);
            texto_arena(j, u, yy, runas[1 + random(4)]);
        end;
        delay(110);
    end;
    restaurar_tela;
end;

procedure anim_pascal_man_dup(j : integer; ok : boolean);
var
    k, gx : integer;
begin
    if j = 1 then gx := P1_X + 7 else gx := P2_X - 7;
    for k := 1 to 6 do
    begin
        limpar_arena;
        textbackground(black);
        textcolor(LightCyan);
        texto_arena(j, 17, SPRITE_Y - 1, 'dup;');
        if ok then
        begin
            if ((k mod 2) = 1) or (k >= 5) then
                perso_parado(gx, SPRITE_Y, 6, 10, 7, 9);
        end
        else
        begin
            if k <= 2 then
                perso_parado(gx, SPRITE_Y, 6, 10, 7, 9)
            else
            begin
                textcolor(LightRed);
                texto_arena(j, 19, SPRITE_Y + 3, 'X');
            end;
        end;
        delay(150);
    end;
    restaurar_tela;
end;

procedure anim_pascal_man_end(j : integer; ok : boolean);
var
    k, r, cor : integer;
begin
    for k := 0 to 4 do
    begin
        limpar_arena;
        textbackground(black);
        textcolor(White);
        texto_arena(j, 60, 8 + k, 'end.');
        delay(90);
    end;
    if ok then
    begin
        for k := 1 to 8 do
        begin
            limpar_arena;
            if (k mod 2) = 1 then cor := Red else cor := White;
            for r := 0 to 6 do bloco(j, 60, SPRITE_Y + r, 6, cor);
            textbackground(cor);
            if (k mod 2) = 1 then textcolor(White) else textcolor(Red);
            texto_arena(j, 61, SPRITE_Y + 3, 'END.');
            textbackground(black);
            delay(80);
        end;
    end
    else
    begin
        limpar_arena;
        textbackground(black);
        textcolor(White);
        texto_arena(j, 60, 12, 'end.');
        delay(250);
        textcolor(LightRed);
        texto_arena(j, 60, 13, 'ERRO!');
        delay(600);
    end;
    restaurar_tela;
end;

procedure ativar_napoleao(j : integer);
begin
    napoleao_usado[j] := True;
    anim_napoleao(j);
    napoleao_ativo[j] := True;
    napoleao_rod[j] := NAPOLEAO_RODADAS;
    poder[j] := 1;
    restaurar_tela;
    mensagem(j, 'Napoleao ativo! +10 dano, 2 golpes livres (3 rodadas)', yellow);
end;

procedure fim_napoleao(j : integer);
begin
    napoleao_ativo[j] := False;
    napoleao_rod[j] := 0;
    vida[j] := vida[j] - NAPOLEAO_PERDA;
    restaurar_tela;
    mensagem(j, 'Napoleao acabou: -50 vida! Voce ainda age nesta rodada.', lightred);
end;

function escolha_jogador(j : integer) : integer;
begin
    if j = 1 then escolha_jogador := p1_escolha
    else escolha_jogador := p2_escolha;
end;

procedure usar_habilidade(j, op, bonus, custo : integer);
var
    adv, esc, lata, nivel, cura : integer;
    ok : boolean;
begin
    if j = 1 then adv := 2 else adv := 1;
    esc := escolha_jogador(j);

    case esc of
        1:  { Pascal man }
        begin
            case op of
                1:
                begin
                    chance[j] := random(51);
                    nivel := 1;
                    dano := 20 + buff[j] + bonus;
                    if chance[j] = 50 then
                    begin
                        nivel := 3;
                        dano := 40 + buff[j] + bonus;
                    end
                    else if chance[j] = 25 then
                    begin
                        nivel := 2;
                        dano := 30 + buff[j] + bonus;
                    end;
                    chance[j] := 0;
                    vida[adv] := vida[adv] - dano;
                    anim_pascal_man_write(j, nivel);
                end;
                2:
                begin
                    buff[j] := 10;
                    passou_buff[j] := 0;
                    primeira_passada[j] := 1;
                    anim_pascal_man_aura(j);
                    mensagem(j, 'aura_tenebre: +10 de dano nos proximos golpes!', lightmagenta);
                end;
                3:
                begin
                    chance[j] := random(3);
                    ok := (chance[j] = 2);
                    chance[j] := 0;
                    if ok then pular_partida_oponente[j] := 1;
                    anim_pascal_man_dup(j, ok);
                    if ok then mensagem(j, 'dup! Pascal man joga de novo!', lightcyan)
                    else mensagem(j, 'dup falhou...', lightred);
                end;
                4:
                begin
                    chance[j] := random(100);
                    ok := (chance[j] = 82);
                    chance[j] := 0;
                    if ok then
                    begin
                        dano := 100 + buff[j] + bonus;
                        vida[adv] := vida[adv] - dano;
                        poder[j] := poder[j] - (120 - custo);
                    end;
                    anim_pascal_man_end(j, ok);
                    if ok then mensagem(j, 'end.! Golpe raro: ' + inteiro_texto(dano) + ' de dano!', yellow)
                    else mensagem(j, 'end. nao compilou... sem dano.', lightred);
                end;
            end;
        end;

        2:  { Coder man }
        begin
            case op of
                1:
                begin
                    dano := 20 + buff[j] + bonus;
                    vida[adv] := vida[adv] - dano;
                    coder_man_exclamacao(j);
                end;
                2:
                begin
                    lata := random(3);
                    if lata = 1 then
                    begin
                        dano := 30 + bonus;
                        vida[adv] := vida[adv] - dano;
                    end
                    else
                    begin
                        buff[j] := 10;
                        passou_buff[j] := 0;
                        primeira_passada[j] := 1;
                    end;
                    coder_man_coca(j, lata);
                    if lata = 1 then mensagem(j, 'Coca-Cola atingiu! -' + inteiro_texto(dano) + ' de vida!', lightred)
                    else mensagem(j, 'Coca-Cola: +10 de dano nos proximos golpes!', yellow);
                end;
                3:
                begin
                    pular_partida_oponente[j] := 1;
                    coder_man_banco(j);
                    mensagem(j, 'Banco travado! P' + inteiro_texto(adv) + ' perde a vez!', lightgreen);
                end;
                4:
                begin
                    cura := 1;
                    if coder_man_vida_p[j] <> 5 then
                    begin
                        cura := 10;
                        coder_man_vida_p[j] := coder_man_vida_p[j] + 1;
                        if coder_man_vida_p[j] = 3 then cura := 20;
                    end;
                    vida[j] := vida[j] + cura;
                    if vida[j] > vida_total[j] then vida[j] := vida_total[j];
                    coder_man_escudo(j);
                    mensagem(j, 'Site duro de derrubar: +' + inteiro_texto(cura) + ' de vida!', lightcyan);
                end;
            end;
        end;

        3:  { Gold design }
        begin
            if napoleao_ativo[j] then
            begin
                case op of
                    1:
                    begin
                        dano := 30 + buff[j] + bonus;
                        vida[adv] := vida[adv] - dano;
                        anim_pincel(j);
                    end;
                    2:
                    begin
                        dano := 40 + buff[j] + bonus;
                        vida[adv] := vida[adv] - dano;
                        anim_design(j);
                    end;
                end;
            end
            else
            begin
                case op of
                    1:
                    begin
                        dano := 20 + buff[j] + bonus;
                        vida[adv] := vida[adv] - dano;
                        anim_pincel(j);
                    end;
                    2:
                    begin
                        dano := 40 + buff[j] + bonus;
                        vida[adv] := vida[adv] - dano;
                        anim_design(j);
                    end;
                    3: ativar_napoleao(j);
                    4:
                    begin
                        dano := 60 + buff[j] + bonus;
                        vida[adv] := vida[adv] - dano;
                        anim_persas(j);
                    end;
                end;
            end;
        end;

        4:  { Iguana }
        begin
            case op of
                1:
                begin
                    dano := 30 + buff[j] + bonus;
                    vida[adv] := vida[adv] - dano;
                    anim_chuva_provas(j);
                end;
                2:
                begin
                    dano := 60 + buff[j] + bonus;
                    vida[adv] := vida[adv] - dano;
                    anim_iguana_mor(j);
                end;
                3:
                begin
                    paralisado_rod[adv] := 2;
                    anim_olhar_fatal(j);
                    mensagem(j, 'Olhar Fatal! P' + inteiro_texto(adv) + ' paralisado por 2 rodadas!', lightcyan);
                end;
                4:
                begin
                    vida[j] := vida[j] + 30;
                    if vida[j] > vida_total[j] then vida[j] := vida_total[j];
                    anim_recuperacao(j);
                    mensagem(j, 'Recuperacao! +30 de vida!', lightgreen);
                end;
            end;
        end;
    end;
end;

procedure processar_tecla(j : integer);
var
    io, custo, bonus, op, esc : integer;
    acao : boolean;
begin
    io := j + 1;     { indice em opcao[]: P1 = 2, P2 = 3 }

    if tecla = #0 then
    begin
        tecla := readkey;
        case tecla of
            #72: Dec(opcao[io]);
            #80: Inc(opcao[io]);
        end;
        if opcao[io] < 1 then opcao[io] := 6;
        if opcao[io] > 6 then opcao[io] := 1;
        exit;
    end;

    if tecla <> #13 then exit;

    acao := False;
    op := 0;
    bonus := 0;

    if opcao[io] = 5 then
    begin
        modo_inv[j] := not modo_inv[j];
        if modo_inv[j] then opcao[io] := 1;
    end
    else if opcao[io] = 6 then
    begin
        acao := True;
        bonus := iniciar_rodada(j);
    end
    else if modo_inv[j] then
    begin
        if quantidade_item(j, opcao[io]) <= 0 then
            mensagem(j, 'Voce nao tem ' + nomes_itens[opcao[io]] + '!', lightred)
        else
        begin
            acao := True;
            bonus := iniciar_rodada(j);
            if vida[j] > 0 then aplicar_item(j, opcao[io]);
            modo_inv[j] := False;
            opcao[io] := 5;
        end;
    end
    else
    begin
        esc := escolha_jogador(j);
        if (esc = 3) and napoleao_ativo[j] and (opcao[io] in [3, 4]) then
            mensagem(j, 'No modo Napoleao use apenas Corte Limpo ou Avancada!', lightred)
        else if (esc = 3) and (opcao[io] = 3) and napoleao_usado[j] then
            mensagem(j, 'Napoleao ja foi usado!', lightred)
        else
        begin
            custo := custo_habilidade(esc, opcao[io], j);
            if poder[j] < custo then
                erro_poder(j, custo)
            else
            begin
                acao := True;
                poder[j] := poder[j] - custo;
                bonus := iniciar_rodada(j);
                dano := 0;
                if vida[j] > 0 then
                begin
                    op := opcao[io];
                    usar_habilidade(j, op, bonus, custo);
                end;
            end;
        end;
    end;

    if acao then
    begin
        { o buff dura 2 acoes depois de ser ativado }
        if passou_buff[j] = 1 then
            buff[j] := 0
        else if primeira_passada[j] = 0 then
            passou_buff[j] := 1;
        primeira_passada[j] := 0;

        { dup / banco travado: o jogador joga de novo }
        if pular_partida_oponente[j] = 1 then
            pular_partida_oponente[j] := 0
        else
            vez := 3 - j;
        inicio_turno := True;

        if poder[j] < 0 then poder[j] := 0;
        if (not napoleao_ativo[j]) and (paralisado_rod[j] = 0) and (poder[j] < poder_total[j]) then
        begin
            poder[j] := poder[j] + 20;
            if poder[j] > poder_total[j] then poder[j] := poder_total[j];
        end;
    end;
end;

procedure jogo;
var
    passe, j : integer;
    turno_pulado : boolean;
    salvo1, salvo2 : array[1..NUM_ITENS] of integer;
begin
    case p1_escolha of
        1, 2: begin vida[1] := 200; poder[1] := 120; end;
        3:    begin vida[1] := 220; poder[1] := 80;  end;
        4:    begin vida[1] := 180; poder[1] := 160; end;
    end;

    case p2_escolha of
        1, 2: begin vida[2] := 200; poder[2] := 120; end;
        3:    begin vida[2] := 220; poder[2] := 80;  end;
        4:    begin vida[2] := 180; poder[2] := 160; end;
    end;

    poder_total[1] := poder[1];
    poder_total[2] := poder[2];
    vida_total[1] := vida[1];
    vida_total[2] := vida[2];

    opcao[2] := 1;
    opcao[3] := 1;
    sair[2] := False;
    passe := 0;
    dano := 0;

    for i := 1 to 2 do
    begin
        buff[i] := 0;
        passou_buff[i] := 0;
        primeira_passada[i] := 0;
        pular_partida_oponente[i] := 0;
        chance[i] := 0;
        coder_man_vida_p[i] := 0;
        modo_inv[i] := False;
        veneno[i] := 0;
        regen[i] := 0;
        livro_rod[i] := 0;
        cafe_rod[i] := 0;
        cafe_acum[i] := 0;
        napoleao_rod[i] := 0;
        napoleao_usado[i] := False;
        napoleao_ativo[i] := False;
        paralisado_rod[i] := 0;
    end;

    for i := 1 to NUM_ITENS do
    begin
        salvo1[i] := quantia_item1[i];
        salvo2[i] := quantia_item2[i];
    end;

    if comeco = 1 then vez := 1 else vez := 2;
    inicio_turno := True;

    clrscr;

    repeat
        for i := 1 to 2 do
        begin
            if vida[i] > vida_total[i] then vida[i] := vida_total[i];
            if poder[i] > poder_total[i] then poder[i] := poder_total[i];
        end;

        atualizar_painel(1);
        atualizar_painel(2);

        turno_pulado := False;
        j := vez;

        { efeitos de INICIO DE TURNO: so uma vez por turno (nao a cada tecla) }
        if inicio_turno then
        begin
            inicio_turno := False;

            if napoleao_ativo[j] then
            begin
                napoleao_rod[j] := napoleao_rod[j] - 1;
                if napoleao_rod[j] <= 0 then fim_napoleao(j);
            end;

            if (vida[j] > 0) and (paralisado_rod[j] > 0) then
            begin
                mensagem(j, 'P' + inteiro_texto(j) + ' paralisado pelo Olhar Fatal! Perdeu a vez.', lightred);
                paralisado_rod[j] := paralisado_rod[j] - 1;
                vez := 3 - j;
                inicio_turno := True;
                turno_pulado := True;
            end;
        end;

        if (not turno_pulado) and (vida[1] > 0) and (vida[2] > 0) then
        begin
            tecla := readkey;
            if tecla = #27 then sair[2] := True
            else processar_tecla(j);
        end;

        delay(80);
        if (vida[1] <= 0) or (vida[2] <= 0) then passe := 1;
    until (sair[2]) or (passe = 1);

    if passe = 1 then
    begin
        barra_status(1, 15, 17);
        barra_status(2, 50, 5);
        textbackground(black);
        textcolor(yellow);
        gotoxy(30, 14);
        if (vida[1] <= 0) and (vida[2] <= 0) then write('EMPATE!')
        else if vida[1] <= 0 then write('P2 VENCEU!')
        else write('P1 VENCEU!');
        gotoxy(30, 15);
        write('Pressione uma tecla...');
    end;

    for i := 1 to NUM_ITENS do
    begin
        quantia_item1[i] := salvo1[i];
        quantia_item2[i] := salvo2[i];
    end;
end;

begin
    perso_nome[1] := 'personagem';
    perso_nome[2] := 'personagem';
    textbackground(0);
    clrscr;
    primeira_passagem := 0;
    p1_escolha := 3;
    p2_escolha := 4;
    opcao[1] := 1;

    repeat
        menu;
        tecla := readkey;
        primeira_passagem := 1;
        if tecla = #0 then
        begin
            tecla := ReadKey;
            case tecla of
                #72: Dec(opcao[1]);
                #80: Inc(opcao[1]);
            end;
        end
        else if tecla = #13 then
        begin
            case opcao[1] of
                1: begin
                       randomize;
                       textbackground(0);
                       ClrScr;
                       epoca := 1;
                       comeco := random(2);
                       jogo;
                       epoca := 0;
                       ReadKey;
                   end;
                2: Tela_personagens;
                3: Selecao_itens;
                4: sair[1] := True;
            end;
        end;

        if opcao[1] < 1 then opcao[1] := 4;
        if opcao[1] > 4 then opcao[1] := 1;
        textbackground(black);
        clrscr;
    until sair[1];

    TextBackground(black);
    ClrScr;
    TextColor(Yellow);
    Write('Ate a proxima!');
    ReadKey;
end.