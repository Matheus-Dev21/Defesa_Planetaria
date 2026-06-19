// ==========================================
// JOGO: DEFESA PLANETÁRIA - EDIÇÃO ARCADE
// ==========================================

import processing.sound.*; 

int estadoJogo = 0; 
// 0: Menu | 1: Pre-Fase | 2: Jogando | 3: Game Over 
// 4: Vitória | 5: Créditos | 6: Inserir Nome | 7: High Scores | 8: Seleção de Fase
// 9: Opções de Áudio

int pontuacao = 0;
int faseAtual = 1;
int framesFase = 0;
final int TEMPO_MAX_FASE = 3 * 60 * 30; // 3 minutos para Fases 1 e 2
final int TEMPO_ESPERA_BOSS = 90 * 30;  // 90 segundos para o Boss surgir na Fase 3

// Variáveis Globais de Volume (Valores entre 0.0 e 1.0)
float volumeBGM = 0.5;
float volumeSFX = 0.5;

// Limites da Área de Ação (60% da tela no centro)
float limiteEsq, limiteDir;

// Objetos e Listas
NaveJogador jogador;
Chefao boss;
ArrayList<Tiro> tiros;
ArrayList<TiroInimigo> tirosInimigos;
ArrayList<Inimigo> inimigos;
ArrayList<Particula> particulas;
ArrayList<Recorde> placar;
GerenteSom gerenteSom; 

// Declaração dos Sprites (Imagens)
PImage imgJogador;
PImage imgInimigo;
PImage imgBoss;

boolean esquerda = false, direita = false;
boolean bossSpawnado = false; 
String nomeAtual = "";

void setup() {
  size(800, 600);
  frameRate(30);
  
  limiteEsq = width * 0.2; 
  limiteDir = width * 0.8; 
  
  // Inicialização do Gerente de Som
  gerenteSom = new GerenteSom(this);
  
  // Carregamento dos Sprites a partir da pasta 'data'
  try {
    imgJogador = loadImage("nave.png");
    imgInimigo = loadImage("inimigo.png");
    imgBoss = loadImage("boss.png");
  } catch (Exception e) {
    println("Alerta: Erro ao carregar uma ou mais imagens. Verifique se os arquivos estão na pasta 'data'.");
  }
  
  placar = new ArrayList<Recorde>();
  placar.add(new Recorde("TETEU", 5000));
  placar.add(new Recorde("ALPHA", 3000));
  placar.add(new Recorde("BRAVO", 1500));
  
  iniciarFase();
}

void draw() {
  background(10, 10, 25);
  desenharGradeEBarreiras();
  
  switch(estadoJogo) {
    case 0: telaMenu(); break;
    case 1: telaPreFase(); break;
    case 2: telaJogando(); break;
    case 3: telaGameOver(); break;
    case 4: telaVitoria(); break;
    case 5: telaCreditos(); break;
    case 6: telaInserirNome(); break;
    case 7: telaPlacar(); break;
    case 8: telaSelecaoFase(); break; 
    case 9: telaOpcoes(); break; 
  }
  
  gerenteSom.atualizarBGM();
}

void desenharGradeEBarreiras() {
  stroke(40, 20, 70);
  strokeWeight(1);
  for (int i = 0; i < width; i += 40) line(i, 0, i, height);
  for (int i = 0; i < height; i += 40) line(0, i, width, i);

  stroke(0, 255, 255, 150);
  strokeWeight(4);
  line(limiteEsq, 0, limiteEsq, height);
  line(limiteDir, 0, limiteDir, height);
  
  noStroke();
  fill(0, 0, 0, 150);
  rectMode(CORNER);
  rect(0, 0, limiteEsq, height);
  rect(limiteDir, 0, width - limiteDir, height);
}

void telaMenu() {
  textAlign(CENTER, CENTER);
  fill(255, 0, 128); textSize(52); text("DEFESA PLANETÁRIA", width/2 + 4, height/3 + 4);
  fill(0, 255, 255); textSize(50); text("DEFESA PLANETÁRIA", width/2, height/3);
  
  textSize(18); fill(200);
  text("[ A / D ou SETAS ] MOVER  |  [ ESPAÇO ] ATIRAR", width/2, height/2);
  
  if (frameCount % 30 < 15) {
    fill(255, 255, 0); textSize(22); text("CLIQUE PARA INICIAR", width/2, height/1.5);
  }
  
  desenharBotao(width - 100, 40, "CRÉDITOS");
  desenharBotao(100, 40, "PLACAR");
  desenharBotao(width/2, height - 80, "OPÇÕES"); 
}

void telaOpcoes() {
  textAlign(CENTER, CENTER);
  fill(0, 255, 255); textSize(40); text("OPÇÕES DE ÁUDIO", width/2, 100);

  float sliderX = width/2 - 100;
  
  // Slider BGM
  float bgmY = 220;
  fill(255); textSize(18); text("Volume da Música: " + int(volumeBGM * 100) + "%", width/2, bgmY - 30);
  stroke(0, 255, 255); strokeWeight(2); fill(15, 15, 40);
  rectMode(CORNER);
  rect(sliderX, bgmY, 200, 20, 5);
  fill(0, 255, 255);
  rect(sliderX, bgmY, volumeBGM * 200, 20, 5);
  
  // Slider SFX
  float sfxY = 340;
  fill(255); textSize(18); text("Volume dos Efeitos: " + int(volumeSFX * 100) + "%", width/2, sfxY - 30);
  stroke(0, 255, 255); strokeWeight(2); fill(15, 15, 40);
  rect(sliderX, sfxY, 200, 20, 5);
  fill(255, 0, 128);
  rect(sliderX, sfxY, volumeSFX * 200, 20, 5);

  if (mousePressed) {
    if (mouseX >= sliderX && mouseX <= sliderX + 200) {
      if (mouseY >= bgmY && mouseY <= bgmY + 20) {
        volumeBGM = constrain((mouseX - sliderX) / 200.0, 0, 1);
        gerenteSom.atualizarVolumeDireto();
      }
      if (mouseY >= sfxY && mouseY <= sfxY + 20) {
        volumeSFX = constrain((mouseX - sliderX) / 200.0, 0, 1);
      }
    }
  }

  desenharBotao(width/2, height - 100, "VOLTAR");
}

void telaSelecaoFase() {
  textAlign(CENTER, CENTER);
  fill(0, 255, 255); textSize(40); text("SELECIONE A FASE", width/2, 100);

  desenharBotaoGrande(width/2, 230, "FASE 1");
  desenharBotaoGrande(width/2, 330, "FASE 2");
  desenharBotaoGrande(width/2, 430, "FASE 3 (CHEFÃO)");

  fill(255, 0, 128); textSize(16); text("< CLIQUE FORA DOS BOTÕES PARA VOLTAR >", width/2, height - 60);
}

void telaPreFase() {
  textAlign(CENTER, CENTER);
  fill(0, 255, 255); textSize(40);
  text("FASE " + faseAtual, width/2, height/2 - 20);
  fill(255); textSize(20);
  text("Iniciando em " + (3 - (frameCount % 90) / 30) + "...", width/2, height/2 + 30);
  
  if (frameCount % 90 == 0) estadoJogo = 2; 
}

void telaJogando() {
  framesFase++;
  
  if (faseAtual == 3 && framesFase >= TEMPO_ESPERA_BOSS && !bossSpawnado) {
    boss = new Chefao();
    bossSpawnado = true;
    inimigos.clear(); 
  }

  if (faseAtual < 3 && framesFase >= TEMPO_MAX_FASE && boss == null) {
    faseAtual++;
    iniciarFase();
    estadoJogo = 1;
  }

  jogador.atualizar();
  jogador.desenhar();
  
  float chanceSpawn = 3 + faseAtual + (framesFase / 1000.0);
  if (boss == null && !bossSpawnado && random(100) < chanceSpawn) {
    inimigos.add(new Inimigo(random(limiteEsq + 20, limiteDir - 20), -50));
  }
  
  if (boss != null) {
    boss.atualizar();
    if (boss != null) boss.desenhar();
  }

  atualizarListas();
  desenharHUD();
}

void atualizarListas() {
  for (int i = tiros.size() - 1; i >= 0; i--) {
    Tiro t = tiros.get(i);
    t.atualizar(); t.desenhar();
    if (t.y < 0) tiros.remove(i);
  }
  
  for (int i = tirosInimigos.size() - 1; i >= 0; i--) {
    TiroInimigo t = tirosInimigos.get(i);
    t.atualizar(); t.desenhar();
    if (dist(t.x, t.y, jogadorX(), jogadorY()) < 20) { 
      estadoJogo = 3; 
    }
    if (t.y > height) tirosInimigos.remove(i);
  }

  for (int i = inimigos.size() - 1; i >= 0; i--) {
    Inimigo ini = inimigos.get(i);
    ini.atualizar(); ini.desenhar();
    
    if (dist(ini.x, ini.y, jogadorX(), jogadorY()) < 35) { 
      estadoJogo = 3; 
    }
    if (ini.y > height + 50) { inimigos.remove(i); continue; }
    
    for (int j = tiros.size() - 1; j >= 0; j--) {
      Tiro t = tiros.get(j);
      if (dist(t.x, t.y, ini.x, ini.y) < 30) {
        criarExplosao(ini.x, ini.y, color(255, 100, 0));
        inimigos.remove(i); tiros.remove(j);
        pontuacao += 10 * faseAtual;
        gerenteSom.explosaoInimigo();
        break; 
      }
    }
  }

  for (int i = particulas.size() - 1; i >= 0; i--) {
    Particula p = particulas.get(i);
    p.atualizar(); p.desenhar();
    if (p.estaMorta()) particulas.remove(i);
  }
}

float jogadorX() { return jogador != null ? jogador.x : width/2; }
float jogadorY() { return jogador != null ? jogador.y : height-60; }

void desenharHUD() {
  fill(0, 255, 255); textAlign(LEFT, TOP); textSize(20);
  text("SCORE: " + pontuacao, 20, 20);
  text("FASE: " + faseAtual, 20, 50);
  
  if (faseAtual < 3) {
    int segundosRestantes = (TEMPO_MAX_FASE - framesFase) / 30;
    if (segundosRestantes < 0) segundosRestantes = 0;
    text("TEMPO: " + segundosRestantes + "s", 20, 80);
  } else if (faseAtual == 3 && boss == null) {
    int segundosParaBoss = (TEMPO_ESPERA_BOSS - framesFase) / 30;
    if (segundosParaBoss < 0) segundosParaBoss = 0;
    fill(255, 128, 0);
    text("ALERTA BOSS: " + segundosParaBoss + "s", 20, 80);
  } else {
    fill(255, 0, 0); textAlign(CENTER, TOP); textSize(20);
    text("CHEFÃO HP: " + boss.hp, width/2, 20);
  }
}

void telaGameOver() { desenharTelaFim("GAME OVER", color(255,0,0)); }
void telaVitoria() { desenharTelaFim("VITÓRIA!", color(0,255,0)); }

void desenharTelaFim(String titulo, int cor) {
  textAlign(CENTER, CENTER);
  fill(cor); textSize(55); text(titulo, width/2, height/3);
  fill(255); textSize(26); text("PONTUAÇÃO FINAL: " + pontuacao, width/2, height/2);
  fill(255, 255, 0); textSize(18); text("Clique para Registrar seu Nome", width/2, height/1.5);
}

void telaInserirNome() {
  textAlign(CENTER, CENTER);
  fill(0, 255, 255); textSize(40); text("REGISTRE SUA PONTUAÇÃO", width/2, height/3);
  fill(255); textSize(20); text("Digite seu nome (Até 5 letras) e aperte ENTER:", width/2, height/2 - 30);
  
  fill(255, 0, 128); textSize(50); 
  text(nomeAtual + (frameCount % 30 < 15 ? "_" : ""), width/2, height/2 + 20);
}

void telaPlacar() {
  textAlign(CENTER, CENTER);
  fill(0, 255, 255); textSize(40); text("MAIORES PONTUAÇÕES", width/2, 80);
  
  textSize(22);
  for (int i = 0; i < placar.size() && i < 7; i++) { 
    Recorde r = placar.get(i);
    fill(i == 0 ? color(255, 255, 0) : color(255));
    text((i+1) + ". " + r.nome + " ..... " + r.pontuacao, width/2, 150 + (i * 35));
  }
  
  fill(255, 0, 128); textSize(18); text("< CLIQUE PARA VOLTAR AO MENU >", width/2, height - 60);
}

void telaCreditos() {
  textAlign(CENTER, CENTER); fill(0, 255, 255); textSize(40); text("CRÉDITOS", width/2, height/3);
  fill(255); textSize(28); text("Criação de Teteu Studios", width/2, height/2);
  fill(255, 255, 0); textSize(16); text("< CLIQUE PARA VOLTAR >", width/2, height/1.5);
}

// ==========================================
// CONTROLES E EVENTOS
// ==========================================
void iniciarFase() {
  framesFase = 0;
  bossSpawnado = false;
  boss = null;
  inimigos = new ArrayList<Inimigo>();
  tiros = new ArrayList<Tiro>();
  tirosInimigos = new ArrayList<TiroInimigo>();
  particulas = new ArrayList<Particula>(); 
  jogador = new NaveJogador();
}

void prepararFaseEscolhida(int fase) {
  faseAtual = fase;
  pontuacao = 0; 
  iniciarFase();
  estadoJogo = 1; 
}

void criarExplosao(float x, float y, int corBase) {
  for (int i = 0; i < 25; i++) particulas.add(new Particula(x, y, corBase));
}

void mousePressed() {
  if (estadoJogo == 0) {
    if (mouseHover(width - 100, 40, 140, 40)) estadoJogo = 5; 
    else if (mouseHover(100, 40, 140, 40)) estadoJogo = 7; 
    else if (mouseHover(width/2, height - 80, 140, 40)) estadoJogo = 9; 
    else {
      if (mouseY > 120) estadoJogo = 8; 
    }
  } 
  else if (estadoJogo == 8) { 
    if (mouseHover(width/2, 230, 300, 60)) prepararFaseEscolhida(1);
    else if (mouseHover(width/2, 330, 300, 60)) prepararFaseEscolhida(2);
    else if (mouseHover(width/2, 430, 300, 60)) prepararFaseEscolhida(3);
    else estadoJogo = 0; 
  }
  else if (estadoJogo == 3 || estadoJogo == 4) {
    estadoJogo = 6; 
    nomeAtual = "";
  }
  else if (estadoJogo == 5 || estadoJogo == 7) estadoJogo = 0;
  else if (estadoJogo == 9) {
    if (mouseHover(width/2, height - 100, 140, 40)) estadoJogo = 0; 
  }
}

void keyPressed() {
  if (estadoJogo == 1 || estadoJogo == 2) {
    if (key == 'A' || key == 'a' || keyCode == LEFT) esquerda = true;
    if (key == 'D' || key == 'd' || keyCode == RIGHT) direita = true;
    if (key == ' ' && estadoJogo == 2 && jogador != null) {
      tiros.add(new Tiro(jogador.x, jogador.y - 20));
      gerenteSom.laser();
    }
  } 
  else if (estadoJogo == 6) { 
    if (key == BACKSPACE && nomeAtual.length() > 0) {
      nomeAtual = nomeAtual.substring(0, nomeAtual.length() - 1);
    } else if (key == ENTER || key == RETURN) {
      if (nomeAtual.length() > 0) salvarRecorde();
    } else if (nomeAtual.length() < 5 && Character.isLetter(key)) {
      nomeAtual += Character.toUpperCase(key);
    }
  }
}

void keyReleased() {
  if (key == 'A' || key == 'a' || keyCode == LEFT) esquerda = false;
  if (key == 'D' || key == 'd' || keyCode == RIGHT) direita = false;
}

void salvarRecorde() {
  placar.add(new Recorde(nomeAtual, pontuacao));
  for (int i = 0; i < placar.size() - 1; i++) {
    for (int j = 0; j < placar.size() - i - 1; j++) {
      if (placar.get(j).pontuacao < placar.get(j+1).pontuacao) {
        Recorde temp = placar.get(j);
        placar.set(j, placar.get(j+1));
        placar.set(j+1, temp);
      }
    }
  }
  estadoJogo = 7; 
}

void desenharBotao(float x, float y, String texto) {
  rectMode(CENTER); stroke(0, 255, 255); strokeWeight(2);
  fill(mouseHover(x, y, 140, 40) ? color(255, 0, 128) : color(15, 15, 40));
  rect(x, y, 140, 40, 8);
  fill(255); noStroke(); textAlign(CENTER, CENTER); textSize(14); text(texto, x, y);
}

void desenharBotaoGrande(float x, float y, String texto) {
  rectMode(CENTER); stroke(255, 0, 128); strokeWeight(3);
  fill(mouseHover(x, y, 300, 60) ? color(0, 255, 255, 80) : color(15, 15, 40));
  rect(x, y, 300, 60, 10);
  fill(255); noStroke(); textAlign(CENTER, CENTER); textSize(24); text(texto, x, y);
}

boolean mouseHover(float x, float y, float w, float h) {
  return mouseX >= x - w/2 && mouseX <= x + w/2 && mouseY >= y - h/2 && mouseY <= y + h/2;
}

// ==========================================
// GERENTE DE SOM
// ==========================================
class GerenteSom {
  SoundFile somLaser;
  SoundFile somExplosao;
  SoundFile somExplosaoBoss;
  SoundFile bgm;
  boolean bgmTocando = false;

  GerenteSom(PApplet app) {
    try {
      somLaser = new SoundFile(app, "laser.wav");
      somExplosao = new SoundFile(app, "explosao.wav");
      somExplosaoBoss = new SoundFile(app, "explosao_boss.wav");
      bgm = new SoundFile(app, "musica_fundo.mp3");
    } catch (Exception e) {
      println("Alerta: Não foi possível carregar os áudios. Verifique a pasta 'data'.");
    }
  }

  void atualizarBGM() {
    if (bgm != null && !bgmTocando) {
      bgm.loop();
      bgm.amp(volumeBGM);
      bgmTocando = true;
    }
  }

  void atualizarVolumeDireto() {
    if (bgm != null && bgmTocando) {
      bgm.amp(volumeBGM);
    }
  }

  void laser() {
    if (somLaser != null) {
      somLaser.amp(volumeSFX);
      somLaser.play();
    }
  }

  void explosaoInimigo() {
    if (somExplosao != null) {
      somExplosao.amp(volumeSFX);
      somExplosao.play();
    }
  }

  void explosaoBoss() {
    if (somExplosaoBoss != null) {
      somExplosaoBoss.amp(volumeSFX);
      somExplosaoBoss.play();
    }
  }
}

// ==========================================
// CLASSES DO JOGO
// ==========================================
class Recorde {
  String nome; int pontuacao;
  Recorde(String n, int p) { nome = n; pontuacao = p; }
}

class NaveJogador {
  float x, y, velocidade = 9;
  NaveJogador() { x = width / 2; y = height - 60; }
  void atualizar() {
    if (esquerda && x > limiteEsq + 20) x -= velocidade;
    if (direita && x < limiteDir - 20) x += velocidade;
  }
  
  void desenhar() {
    if (imgJogador != null) {
      imageMode(CENTER);
      image(imgJogador, x, y, 50, 50); // Desenha o sprite da nave (50x50 pixels)
    } else {
      // Desenho de segurança caso a imagem falte na pasta
      rectMode(CENTER);
      fill(0, 150, 255);
      triangle(x, y - 20, x - 20, y + 20, x + 20, y + 20);
      fill(255, 0, 128); rect(x, y + 20, 10, 15);
    }
  }
}

class Inimigo {
  float x, y, velocidade;
  Inimigo(float posX, float posY) {
    x = posX; y = posY;
    velocidade = random(4, 8) + (faseAtual * 1.5); 
  }
  void atualizar() { y += velocidade; }
  
  void desenhar() {
    if (imgInimigo != null) {
      imageMode(CENTER);
      image(imgInimigo, x, y, 40, 30); // Desenha o sprite do inimigo comum (40x30 pixels)
    } else {
      // Desenho de segurança caso a imagem falte na pasta
      rectMode(CENTER);
      fill(255, 50, 50); rect(x, y, 40, 30, 5);
      fill(255, 255, 0); rect(x, y + 10, 20, 5);
    }
  }
}

class Tiro {
  float x, y, velocidade = 16;
  Tiro(float posX, float posY) { x = posX; y = posY; }
  void atualizar() { y -= velocidade; }
  void desenhar() { rectMode(CENTER); fill(255, 255, 0); rect(x, y, 6, 20, 3); }
}

class TiroInimigo {
  float x, y, velocidade = 10;
  TiroInimigo(float posX, float posY) { x = posX; y = posY; }
  void atualizar() { y += velocidade; }
  void desenhar() { rectMode(CENTER); fill(255, 0, 128); ellipse(x, y, 10, 10); }
}

class Particula {
  float x, y, velX, velY, tamanho, opacidade; int cor;
  Particula(float posX, float posY, int corBase) {
    x = posX; y = posY; velX = random(-6, 6); velY = random(-6, 6);
    tamanho = random(4, 10); opacidade = 255; cor = corBase;
  }
  void atualizar() { x += velX; y += velY; opacidade -= 15; }
  void desenhar() { noStroke(); fill(cor, opacidade); rectMode(CENTER); rect(x, y, tamanho, tamanho); }
  boolean estaMorta() { return opacidade <= 0; }
}

class Chefao {
  float x, y, startX, startY;
  int hp = 40;
  int temporizador = 0;
  boolean mergulhando = false;
  float anguloMergulho = 0;
  float velocidadeBase = 5;
  int direcaoX = 1;

  Chefao() {
    x = width / 2; y = 100;
    startX = x; startY = y;
  }

  void atualizar() {
    temporizador++;

    if (!mergulhando) {
      x += velocidadeBase * direcaoX;
      if (x > limiteDir - 50 || x < limiteEsq + 50) direcaoX *= -1; 
      
      if (frameCount % 30 == 0) tirosInimigos.add(new TiroInimigo(x, y + 20));
      
      if (temporizador > 150) {
        mergulhando = true;
        startX = x; startY = y;
        anguloMergulho = 0;
      }
    } else {
      anguloMergulho += 0.05;
      x = startX + sin(anguloMergulho) * 150; 
      y = startY + sin(anguloMergulho / 2.0) * 400; 
      
      if (dist(x, y, jogadorX(), jogadorY()) < 50) { 
        estadoJogo = 3; 
      }

      if (anguloMergulho >= PI * 2) {
        mergulhando = false; temporizador = 0;
        y = 100; 
      }
    }

    for (int i = tiros.size() - 1; i >= 0; i--) {
      Tiro t = tiros.get(i);
      if (dist(t.x, t.y, x, y) < 60) { 
        hp--;
        criarExplosao(t.x, t.y, color(255)); 
        tiros.remove(i);
        if (hp <= 0) {
          pontuacao += 500;
          pontuacao = (int)(pontuacao * 1.3); 
          
          criarExplosao(x, y, color(255, 0, 128));
          criarExplosao(x+20, y-20, color(0, 255, 255));
          
          gerenteSom.explosaoBoss();
          boss = null; 
          estadoJogo = 4; 
        }
      }
    }
  }

  void desenhar() {
    if (imgBoss != null) {
      imageMode(CENTER);
      image(imgBoss, x, y, 160, 80); // Desenha o sprite do chefe (160x80 pixels)
    } else {
      // Desenho de segurança caso a imagem falte na pasta
      rectMode(CENTER); noStroke();
      if (hp > 20) fill(150, 0, 255); else fill(255, 0, 0);
      rect(x, y, 100, 40, 10); 
      fill(0, 255, 255);
      ellipse(x, y + 10, 40, 40); 
      triangle(x - 50, y, x - 80, y - 40, x - 40, y + 20); 
      triangle(x + 50, y, x + 80, y - 40, x + 40, y + 20); 
    }
  }
}
