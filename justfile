home := home_dir()
dir := home + "/Code/git/my-nvim-config"
lockfile := "nvim-pack-lock.json"

push_pull mode="push" target="":
    #!/usr/bin/env bash
    set -euo pipefail

    case "{{ mode }}" in
        "push")
            echo "Syncing on laptop..."
            cd ~/.config/nvim
            git fetch origin
            git reset --hard origin/private
            git clean -fd
            rm -f *.sh *md LICENSE Makefile
            git log -1 --pretty=%B | grep -q 'chore: Updated nvim-pack-lock.json' &&
                echo "Updating plugins in neovim..." &&
                nvim --headless +'ZPack! restore' +qa &>/dev/null
            echo "Cleaning plugins in neovim..."
            nvim --headless +'ZPack clean' +qa &>/dev/null
            servers="server vps dedirock pi3b"
            [ "{{ target }}" = "pizero" ] && servers="pizero"
            for server in $servers; do
                echo -e "\nTrying to connect to $server..."
                if ping -qc2 -W5 $server >/dev/null; then
                    echo "Syncing on $server..."
                    [[ "$server" == pi* ]] && ssh_target="$server-plain" || ssh_target="$server-ts-plain"
                    ssh "$ssh_target" -T /bin/bash <<'EOF'
                        cd ~/.config/nvim
                        git fetch origin
                        git reset --hard origin/main
                        git clean -fd
                        rm -rf snips
                        rm -f *md LICENSE
                        git log -1 --pretty=%B | grep -q 'chore: Updated nvim-pack-lock.json' &&
                            echo "Updating plugins in neovim..." &&
                            nvim --headless +'ZPack restore' +w +qa &>/dev/null
                        echo "Cleaning plugins in neovim..."
                        nvim --headless +'ZPack clean' +qa &>/dev/null
    EOF
                else
                    echo "Could not connect to $server!"
                fi
            done
            ;;
        "push-local")
            echo "Sending to laptop locally..."
            rsync -achP --exclude={'*.md','*.sh','LICENSE','.*'} "{{ dir }}/" "{{ home }}/.config/nvim/" --delete
            echo "Updating plugins in neovim..."
            nvim --headless +'ZPack! restore' +qa &>/dev/null
            echo "Cleaning plugins in neovim..."
            nvim --headless +'ZPack clean' +qa &>/dev/null
            ;;
        "pull")
            echo "Pulling from laptop..."
            rsync -achP --delete \
                --exclude='.git' --filter='P Makefile' \
                --filter='P *.sh' --filter='P *.md' \
                --filter='P LICENSE' --filter='P .*' \
                "{{ home }}/.config/nvim/" "{{ dir }}/"
            ;;
    esac

push target="":
    #!/bin/sh
    case "{{ target }}" in
        "local")
            just push_pull push-local
            ;;
        "pizero")
            just push_pull push pizero
            ;;
        "clean")
            rm -rf ~/.config/nvim
            git clone --branch private --single-branch {{ dir }} ~/.config/nvim
            for server in server vps pi3b; do \
                echo "Cleaning $server..." && \
                ssh -o ConnectTimeout=5 $server-ts-plain \
                "rm -rf ~/.config/nvim && \
                git clone https://github.com/SinTan1729/my-nvim-config ~/.config/nvim"; \
            done
            ;;
        *)
            just push_pull push
            ;;
    esac

pull:
    just push_pull pull

rebuild mode="":
    #!/bin/sh
    if [ "{{ mode }}" = "all" ]; then
        just push
        just rebuild
    else
        nvim --headless +'ZPack! restore' +qa &>/dev/null
        nvim --headless +'ZPack clean' +qa &>/dev/null
        for server in server vps pi3b; do \
            echo "Syncing plugins in $server..." && \
            ssh -o ConnectTimeout=5 $server-ts-plain \
            "nvim --headless +ZRestore +w +qa >/dev/null 2>&1 && \
             nvim --headless +ZClean +qa >/dev/null 2>&1"; \
        done
    fi

update-lock:
    nvim --headless +'ZPack! update' +qa &>/dev/null
    cp ~/.config/nvim/{{ lockfile }} {{ dir }}
    git add {{ lockfile }}
    git commit -m "chore: Updated {{ lockfile }}"

cherry-pick:
    git switch main
    git cherry-pick private~1..private
    git switch private

commit-lock: update-lock cherry-pick
    git push --all
