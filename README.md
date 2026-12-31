# 한글 가상 키보드 설정 방법 (GNOME, 우분투 26.04)

**터치 화면에서 지구본 키를 누를 때마다 한글 ↔ 영문이 바로 바뀌게 합니다.** 아이폰 키보드와 비슷한 방식입니다.

[English summary](#english-summary)

우분투의 화면 키보드(GNOME On-Screen Keyboard)는 한글을 쓸 수 있지만 이런 점이 불편합니다.

| 원래 GNOME | 이 설정을 쓰면 |
|---|---|
| 지구본 키를 누르면 언어 메뉴가 뜨고 거기서 골라야 함 | 누를 때마다 바로 한/영이 바뀜 |
| 메뉴에서 영어를 고르면 한글 입력기가 빠져 키보드의 한글키가 안 먹음 | 한글키도 계속 동작 |
| 터미널, 주소, 이메일 칸에서는 한글 상태여도 영어 자판이 보임 | 한글 자판이 보임 |
| 한글 입력기가 영문 상태로 시작해 자판이 영어로 나옴 | 한글로 시작 |

## 설치

필요한 것: GNOME 50(우분투 26.04), `ibus-hangul`

```sh
sudo apt install git ibus-hangul
git clone https://github.com/birdhead76/gnome-hangul-osk
cd gnome-hangul-osk
./install.sh
```

`sudo` 없이 실행하세요. 끝나면 **로그아웃한 뒤 다시 로그인**해야 적용됩니다.

입력 언어 목록이 `한국어(Hangul)` 하나로 바뀝니다. 다른 언어도 쓰고 있었다면 아래 "두 언어로 쓰기"를 보세요. 처음 설정은 저장해 두고, `./uninstall.sh`가 되돌립니다.

## 직접 설정하기

`install.sh`가 하는 일은 다음과 같습니다.

```sh
# 1. 확장 복사
mkdir -p ~/.local/share/gnome-shell/extensions
cp -r hangul-osk@local ~/.local/share/gnome-shell/extensions/

# 2. 화면 키보드 켜기 (Settings → Accessibility → Typing → Screen Keyboard)
gsettings set org.gnome.desktop.a11y.applications screen-keyboard-enabled true

# 3. 한글 상태로 시작
gsettings set org.freedesktop.ibus.engine.hangul initial-input-mode hangul

# 4. 입력 언어를 한글 하나만 남기기
gsettings set org.gnome.desktop.input-sources sources "[('ibus', 'hangul')]"
```

로그아웃하고 다시 로그인한 뒤 확장을 켭니다.

```sh
gnome-extensions enable hangul-osk@local
```

영어를 목록에서 빼도 영어를 칠 수 있습니다. 한글 입력기 안에 한글/영문 상태가 둘 다 있기 때문입니다.

### 두 언어로 쓰기

지구본 키를 눌렀을 때 언어 메뉴가 뜨는 원래 방식이 좋다면 영어를 다시 넣으세요. 확장은 이때도 동작해서, 영어를 골라도 한글키가 계속 먹습니다.

```sh
gsettings set org.gnome.desktop.input-sources sources "[('ibus', 'hangul'), ('xkb', 'us')]"
```

## 잘 안 될 때

- **지구본 키를 눌러도 메뉴만 뜨고 영어가 안 됨**: 입력 언어를 바꾼 뒤 다시 로그인하지 않으면 생길 수 있습니다. 다시 로그인하거나, 아래처럼 잠깐 바꿨다가 되돌리세요.
  ```sh
  gsettings set org.gnome.desktop.input-sources sources "[('xkb', 'us')]"; sleep 3
  gsettings set org.gnome.desktop.input-sources sources "[('ibus', 'hangul')]"
  ```
- **비밀번호 칸에 한글 자판이 보임**: 지구본 키를 한 번 눌러 영문으로 바꾸고 입력하세요.
- **확장이 켜져 있는지 확인**: `gnome-extensions info hangul-osk@local`
- **크롬에서 화면 키보드가 안 뜸**: `--enable-wayland-ime --wayland-text-input-version=3` 옵션으로 실행해 보세요. 저희는 이 옵션을 쓰지만, 효과를 따로 비교하지는 않았습니다.

## 어떻게 동작하나

- `ibus-hangul`은 한/영 상태를 `InputMode`라는 값으로 GNOME에 알려 줍니다. 확장은 자판을 통째로 `us`로 바꾸는 대신 이 값만 바꿉니다. 키보드의 한글키를 누른 것과 같습니다.
- 입력 언어가 한글 하나뿐이면 언어 메뉴를 띄우지 않고 `InputMode`를 바로 뒤집습니다.
- GNOME에는 터미널용 한글 자판 그림(`kr-extended`)이 없어서 만들어 넣었습니다. 고친 뒤에는 `hangul-osk@local` 폴더에서 `glib-compile-resources osk.gresource.xml`로 다시 묶습니다.
- GNOME이 입력 언어 목록을 새로 만들 때 한/영 상태 정보를 잃는 경우가 있어, 그 정보를 기억했다가 물려줍니다.

GNOME 안쪽 함수를 바꾸는 방식이라 **GNOME 버전이 바뀌면 고쳐야 할 수 있습니다.** 그래서 50에서만 켜지게 해 두었습니다.

## 확인한 것

- 레노버 TB371FC 태블릿(우분투 26.04, GNOME 50.1, ibus-hangul 1.5.5)에서 한/영 전환이 잘 되는 것을 확인했습니다.
- `test/`는 PC에서 보이지 않는 GNOME을 띄워 키를 눌러 보는 시험입니다. 설치와 되돌리기, 지구본 키, 한글키, Super+Space, 터미널·주소·이메일·비밀번호 칸, 로그인한 채 언어 바꾸기를 확인했습니다. "로그인한 채 언어 바꾸기" 수정은 이 시험으로만 확인했습니다.
  ```sh
  cd test && ./mk.sh && ./run.sh flow-hangul-only.sh   # mmdebstrap 필요, 약 1.1GB
  ```
- 두벌식 자판만 시험했습니다.

## 관련 신고

[gnome-shell #4018](https://gitlab.gnome.org/GNOME/gnome-shell/-/issues/4018): 한국어로 바꿔도 화면 키보드가 영어로 남는 문제

## English summary

A GNOME Shell 50 extension and setup guide for typing Korean on the on-screen keyboard. With `ibus-hangul` as the only input source, the globe key switches between Hangul and Latin at once, without a menu. It also keeps the Hangul key working after English is chosen, and shows Hangul key labels in terminal, URL and e-mail fields. Run `./install.sh` without sudo, then log out and in. `./uninstall.sh` restores the previous settings. Tested on Ubuntu 26.04 with GNOME 50.1 only.

## 라이선스

GPL-2.0-or-later ([LICENSE](LICENSE)). GNOME Shell의 확장이고, 자판 그림은 GNOME Shell의 자판 파일 형식을 따릅니다.

[PadTop](https://github.com/birdhead76/padtop)(태블릿용 리눅스)을 만들며 나온 것입니다. 만든 사람: birdhead76, Claude AI agent
