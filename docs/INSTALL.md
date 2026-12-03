# Install Slate / Instalar o Slate / Instalar Slate

[English](#english) · [Português](#português) · [Español](#español)

---

## English

You need nothing installed beforehand. The installer checks your PC, installs what is missing and sets everything up. About 2 minutes.

### One line (fastest)

Open **PowerShell** (Start menu > type `powershell` > Enter), paste this and press Enter:

```powershell
irm https://raw.githubusercontent.com/marcelofrau/slate-rainmeter/main/get.ps1 | iex
```

It downloads Slate and runs the same guided installer as below. [Read the script](../get.ps1) first if you want to know what it does.

### Step by step

1. **Download.** Open <https://github.com/marcelofrau/slate-rainmeter>, click the green **Code** button, then **Download ZIP**.
2. **Extract.** Open your *Downloads* folder, right-click the ZIP and choose **Extract All...** > **Extract**. Do **not** double-click files while still inside the ZIP.
3. **Run.** In the extracted folder double-click **`Install-Slate.cmd`**.
   - *"Windows protected your PC"* appears? Click **More info**, then **Run anyway**. It is normal for files downloaded from the internet.
4. **Choose your language** (1 English, 2 Português, 3 Español) and press **Enter**.
5. **Answer the questions.** Just press **Enter** every time. The installer may ask to install:
   - **Rainmeter**: the app that draws the widgets.
   - **PowerShell 7**: the widgets use it to read data (weather, GPU, Bluetooth...). The blue "Windows PowerShell" that comes with Windows is *not* enough.
   - **Fonts** Oxanium and Geist Mono: installed only for your user, no admin needed.
   - When Windows asks for permission, click **Yes**.
6. **Done.** Slate appears on your desktop. Right-click the **big clock** > **Slate settings...** to set your city, world clocks and accent color.

### Already use Rainmeter? Install the `.rmskin`

1. Download **`Slate-vX.Y.Z.rmskin`** from the [latest release](https://github.com/marcelofrau/slate-rainmeter/releases/latest) and double-click it. Rainmeter's installer opens: click **Install**.
2. The big clock appears. Right-click it > **Realign widgets** to bring up and place every other card.
3. A `.rmskin` cannot install programs. You still need [PowerShell 7](https://github.com/PowerShell/PowerShell/releases) and the fonts: right-click the `.ttf` files in `Documents\Rainmeter\Skins\Slate\@Resources\Fonts` > **Install**. Or run `Install-Slate.cmd` from the ZIP, which does both.

### If something goes wrong

| Problem | Fix |
|---|---|
| *"Extract the WHOLE zip first"* | You ran the file from inside the ZIP. Extract it (step 2) and run it again. |
| Installer says it cannot install automatically | It opens the download page. Install the program, return to the window, press Enter. |
| Text looks wrong or letters are missing | Run `Install-Slate.cmd` again (it re-checks fonts). Then right-click the big clock > Realign widgets. |
| Widgets not in the right place | Right-click the big clock > **Realign widgets**. |
| Widgets vanish after a reboot | See [Troubleshooting](TROUBLESHOOTING.md#skins-vanish-after-a-reboot-onedrive). The installer already fixes the OneDrive case. |
| Anything else | Open an [issue](https://github.com/marcelofrau/slate-rainmeter/issues) and attach `%TEMP%\slate-install.log` (the installer prints its path on error). |

Updating: Slate shows a small pill on the clock card when a new version exists; one click updates it. Running `Install-Slate.cmd` again is also safe.

---

## Português

Você não precisa instalar nada antes. O instalador verifica seu PC, instala o que faltar e configura tudo. Leva uns 2 minutos.

### Uma linha (mais rápido)

Abra o **PowerShell** (menu Iniciar > digite `powershell` > Enter), cole isto e aperte Enter:

```powershell
irm https://raw.githubusercontent.com/marcelofrau/slate-rainmeter/main/get.ps1 | iex
```

Ele baixa o Slate e roda o mesmo instalador guiado abaixo. [Leia o script](../get.ps1) antes se quiser saber o que ele faz.

### Passo a passo

1. **Baixe.** Abra <https://github.com/marcelofrau/slate-rainmeter>, clique no botão verde **Code** e depois em **Download ZIP**.
2. **Extraia.** Abra a pasta *Downloads*, clique com o botão direito no ZIP e escolha **Extrair tudo...** > **Extrair**. **Não** dê duplo clique nos arquivos de dentro do ZIP.
3. **Execute.** Na pasta extraída, dê duplo clique em **`Install-Slate.cmd`**.
   - Apareceu *"O Windows protegeu seu computador"*? Clique em **Mais informações** e depois em **Executar assim mesmo**. É normal para arquivos baixados da internet.
4. **Escolha o idioma** (1 English, 2 Português, 3 Español) e aperte **Enter**.
5. **Responda às perguntas.** É só apertar **Enter** em todas. O instalador pode pedir para instalar:
   - **Rainmeter**: o app que desenha os widgets.
   - **PowerShell 7**: os widgets usam para ler dados (clima, GPU, Bluetooth...). O "Windows PowerShell" azul que vem com o Windows *não* serve.
   - **Fontes** Oxanium e Geist Mono: instaladas só para o seu usuário, sem precisar de administrador.
   - Quando o Windows pedir permissão, clique em **Sim**.
6. **Pronto.** O Slate aparece na área de trabalho. Clique com o botão direito no **relógio grande** > **Slate settings...** para definir cidade, relógios mundiais e cor de destaque.

### Já usa o Rainmeter? Instale o `.rmskin`

1. Baixe o **`Slate-vX.Y.Z.rmskin`** da [última release](https://github.com/marcelofrau/slate-rainmeter/releases/latest) e dê duplo clique. O instalador do Rainmeter abre: clique em **Install**.
2. O relógio grande aparece. Clique com o botão direito nele > **Realign widgets** para abrir e posicionar todos os outros cards.
3. Um `.rmskin` não instala programas. Você ainda precisa do [PowerShell 7](https://github.com/PowerShell/PowerShell/releases) e das fontes: clique com o botão direito nos `.ttf` de `Documents\Rainmeter\Skins\Slate\@Resources\Fonts` > **Instalar**. Ou rode o `Install-Slate.cmd` do ZIP, que faz os dois.

### Se algo der errado

| Problema | Solução |
|---|---|
| *"Extraia o zip INTEIRO primeiro"* | Você executou de dentro do ZIP. Extraia (passo 2) e execute de novo. |
| O instalador não consegue instalar sozinho | Ele abre a página de download. Instale o programa, volte para a janela e aperte Enter. |
| Texto estranho ou letras faltando | Rode `Install-Slate.cmd` de novo (ele reverifica as fontes). Depois botão direito no relógio grande > Realign widgets. |
| Widgets fora do lugar | Botão direito no relógio grande > **Realign widgets**. |
| Widgets somem depois de reiniciar | Veja [Troubleshooting](TROUBLESHOOTING.md#skins-vanish-after-a-reboot-onedrive). O instalador já corrige o caso do OneDrive. |
| Qualquer outra coisa | Abra uma [issue](https://github.com/marcelofrau/slate-rainmeter/issues) e anexe `%TEMP%\slate-install.log` (o instalador mostra o caminho se der erro). |

Para atualizar: o Slate mostra uma pílula no cartão do relógio quando há versão nova; um clique atualiza. Rodar `Install-Slate.cmd` de novo também é seguro.

---

## Español

No necesitas instalar nada antes. El instalador revisa tu PC, instala lo que falte y lo configura todo. Tarda unos 2 minutos.

### Una línea (más rápido)

Abre **PowerShell** (menú Inicio > escribe `powershell` > Enter), pega esto y pulsa Enter:

```powershell
irm https://raw.githubusercontent.com/marcelofrau/slate-rainmeter/main/get.ps1 | iex
```

Descarga Slate y ejecuta el mismo instalador guiado de abajo. [Lee el script](../get.ps1) antes si quieres saber qué hace.

### Paso a paso

1. **Descarga.** Abre <https://github.com/marcelofrau/slate-rainmeter>, pulsa el botón verde **Code** y luego **Download ZIP**.
2. **Extrae.** Abre la carpeta *Descargas*, clic derecho en el ZIP y elige **Extraer todo...** > **Extraer**. **No** hagas doble clic en los archivos mientras sigas dentro del ZIP.
3. **Ejecuta.** En la carpeta extraída haz doble clic en **`Install-Slate.cmd`**.
   - ¿Aparece *"Windows protegió su PC"*? Pulsa **Más información** y luego **Ejecutar de todas formas**. Es normal en archivos descargados de internet.
4. **Elige el idioma** (1 English, 2 Português, 3 Español) y pulsa **Enter**.
5. **Responde las preguntas.** Solo pulsa **Enter** en todas. El instalador puede pedir instalar:
   - **Rainmeter**: la app que dibuja los widgets.
   - **PowerShell 7**: los widgets lo usan para leer datos (clima, GPU, Bluetooth...). El "Windows PowerShell" azul que trae Windows *no* sirve.
   - **Fuentes** Oxanium y Geist Mono: se instalan solo para tu usuario, sin necesitar administrador.
   - Cuando Windows pida permiso, pulsa **Sí**.
6. **Listo.** Slate aparece en tu escritorio. Clic derecho en el **reloj grande** > **Slate settings...** para elegir tu ciudad, relojes mundiales y color de acento.

### ¿Ya usas Rainmeter? Instala el `.rmskin`

1. Descarga **`Slate-vX.Y.Z.rmskin`** de la [última release](https://github.com/marcelofrau/slate-rainmeter/releases/latest) y haz doble clic. Se abre el instalador de Rainmeter: pulsa **Install**.
2. Aparece el reloj grande. Clic derecho en él > **Realign widgets** para abrir y colocar todas las demás tarjetas.
3. Un `.rmskin` no instala programas. Aún necesitas [PowerShell 7](https://github.com/PowerShell/PowerShell/releases) y las fuentes: clic derecho en los `.ttf` de `Documents\Rainmeter\Skins\Slate\@Resources\Fonts` > **Instalar**. O ejecuta `Install-Slate.cmd` del ZIP, que hace ambas cosas.

### Si algo sale mal

| Problema | Solución |
|---|---|
| *"Extrae el zip COMPLETO primero"* | Ejecutaste el archivo desde dentro del ZIP. Extráelo (paso 2) y ejecútalo otra vez. |
| El instalador no puede instalar solo | Abre la página de descarga. Instala el programa, vuelve a la ventana y pulsa Enter. |
| El texto se ve raro o faltan letras | Ejecuta `Install-Slate.cmd` otra vez (revisa las fuentes). Luego clic derecho en el reloj grande > Realign widgets. |
| Widgets mal colocados | Clic derecho en el reloj grande > **Realign widgets**. |
| Los widgets desaparecen al reiniciar | Mira [Troubleshooting](TROUBLESHOOTING.md#skins-vanish-after-a-reboot-onedrive). El instalador ya arregla el caso de OneDrive. |
| Cualquier otra cosa | Abre un [issue](https://github.com/marcelofrau/slate-rainmeter/issues) y adjunta `%TEMP%\slate-install.log` (el instalador muestra la ruta si hay un error). |

Para actualizar: Slate muestra una píldora en la tarjeta del reloj cuando hay versión nueva; un clic la instala. Ejecutar `Install-Slate.cmd` otra vez también es seguro.
