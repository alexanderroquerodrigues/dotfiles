FROM alpine:latest

ENV TERM=xterm-256color
ENV EDITOR=nvim
ENV GOPATH=/root/go
ENV PATH=/root/go/bin:/usr/local/bin:$PATH

RUN apk add --no-cache \
    neovim \
    git \
    curl \
    wget \
    bash \
    ripgrep \
    fd \
    go \
    nodejs \
    npm \
    openssh-client \
    ca-certificates \
    build-base \
    tree-sitter-cli \
    unzip \
    gzip

# Install vim-plug
RUN curl -fLo /root/.local/share/nvim/site/autoload/plug.vim \
    --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim

RUN mkdir -p /root/.config/nvim

COPY init.lua /root/.config/nvim/init.lua

WORKDIR /root/workspace

# Go tooling: LSP, debugger, linter
RUN go install golang.org/x/tools/gopls@latest
RUN go install github.com/go-delve/delve/cmd/dlv@latest
RUN go install github.com/golangci/golangci-lint/cmd/golangci-lint@latest

# Install Vim plugins
RUN nvim --headless \
    "+PlugInstall --sync" \
    "+qa"

# Install Mason-managed tooling (goimports, gofumpt, etc.)
RUN nvim --headless \
    "+MasonToolsInstallSync" \
    "+qa"

# Install Treesitter parsers
RUN nvim --headless \
    -c "lua require('nvim-treesitter').install({'go', 'gomod', 'gosum', 'lua', 'json', 'yaml', 'bash', 'vim', 'vimdoc'}):wait(300000)" \
    -c "qa"

CMD ["nvim"]

