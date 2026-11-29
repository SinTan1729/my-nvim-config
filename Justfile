dir := "/home/sintan/Code/git/my-nvim-config"
lockfile := "nvim-pack-lock.json"

push:
    ./push_pull.sh push
push-pizero:
    ./push_pull.sh push pizero

pull:
    ./push_pull.sh pull

push-local:
    ./push_pull.sh push-local

push-clean:
    rm -rf ~/.config/nvim
    git clone --branch private --single-branch {{ dir }} ~/.config/nvim
    for server in server vps pi3b; do \
        echo "Cleaning $$server..." && \
        ssh -o ConnectTimeout=5 $$server-ts-plain \
        "rm -rf ~/.config/nvim && \
        git clone https://github.com/SinTan1729/my-nvim-config ~/.config/nvim"; \
    done

rebuild:
    nvim --headless +'ZPack! restore' +qa &>/dev/null
    nvim --headless +'ZPack clean' +qa &>/dev/null
    for server in server vps pi3b; do \
        echo "Syncing plugins in $$server..." && \
        ssh -o ConnectTimeout=5 $$server-ts-plain \
        "nvim --headless +ZRestore +w +qa >/dev/null 2>&1 && \
         nvim --headless +ZClean +qa >/dev/null 2>&1"; \
    done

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

rebuild-all:
    just push
    just rebuild
