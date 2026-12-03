# Melange colorscheme for koa, ported from melange.nvim (savq/melange-nvim v0.9.0).
#
# Palette names follow melange's tiers: a/ greys, b/ bright, c/ regular,
# d/ dark (mostly backgrounds). Styles mirror melange.nvim's highlight groups.
#
# Use it from init.janet:
#
#   (koa/config/include "melange.janet")
#   (koa/colorscheme/activate :melange)

(def melange
  {:palette {:dark {:bg "#2A2520"
                    :overbg "#352F2A"
                    :sel "#4D453E"
                    :com "#A38D78"
                    :faded "#C1A78E"
                    :fg "#ECE1D7"
                    :b-red "#F17C64"
                    :b-yellow "#EBC06D"
                    :b-green "#99D59D"
                    :b-cyan "#88B3B2"
                    :b-blue "#9AACCE"
                    :b-magenta "#CE9BCB"
                    :c-red "#B65C60"
                    :c-yellow "#E49B5D"
                    :c-green "#78997A"
                    :c-cyan "#86A3A3"
                    :c-blue "#697893"
                    :c-magenta "#B380B0"
                    :d-red "#7D2A2F"
                    :d-yellow "#8E733F"
                    :d-green "#1F3521"
                    :d-cyan "#213433"
                    :d-blue "#243146"
                    :d-magenta "#462445"}
             :light {:bg "#F4F0ED"
                     :overbg "#E9E1DB"
                     :sel "#DED2C8"
                     :com "#A38D78"
                     :faded "#867462"
                     :fg "#6B5C4D"
                     :b-red "#C65333"
                     :b-yellow "#C29830"
                     :b-green "#659E69"
                     :b-cyan "#436460"
                     :b-blue "#485F84"
                     :b-magenta "#854882"
                     :c-red "#D7898C"
                     :c-yellow "#CC7F2B"
                     :c-green "#83B887"
                     :c-cyan "#729893"
                     :c-blue "#ABB9D6"
                     :c-magenta "#BE79BB"
                     :d-red "#E0BFBB"
                     :d-yellow "#E2C28C"
                     :d-green "#C6ECC8"
                     :d-cyan "#C2EAE9"
                     :d-blue "#DFE3EB"
                     :d-magenta "#EBDFEA"}}
   :ui {:background :bg
        :foreground :fg
        :cursor {:background :c-yellow :foreground :bg}
        :selection {:background :sel}
        :search {:background :d-yellow :foreground :bg}
        :search-current {:background :b-yellow :foreground :bg :bold true}
        :separator {:foreground :sel}
        :multibuffer-header {:background :overbg :foreground :c-yellow :bold true}
        :multibuffer-header-path {:background :overbg :foreground :faded}
        :panel-title {:foreground :c-yellow :bold true}
        :tree-node {:foreground :fg}
        :tree-edge {:foreground :sel}
        :tree-current {:foreground :b-yellow :bold true}
        :tree-saved {:foreground :c-green}
        :diff-add {:foreground :b-green}
        :diff-delete {:foreground :b-red}
        :line-number {:foreground :sel}
        :line-number-current {:foreground :c-yellow}
        :statusbar {:background :overbg :foreground :fg}
        :workspace-bar {:background :overbg :foreground :faded}
        :workspace-tab {:foreground :faded}
        :workspace-active {:background :sel :foreground :fg :bold true}
        :workspace-overflow {:foreground :com}
        :workspace-dirty {:foreground :c-yellow}
        :buffer-bar {:background :overbg :foreground :faded}
        :buffer-tab {:foreground :faded}
        :buffer-active {:background :sel :foreground :fg :bold true}
        :buffer-overflow {:foreground :com}
        :buffer-dirty {:foreground :c-yellow}
        :border {:foreground :sel}
        :prompt-caret {:foreground :c-yellow}
        :prompt-selection {:background :sel :foreground :fg}
        :scrollbar {:foreground :sel}
        :scrollbar-thumb {:background :faded :foreground :faded}
        :message {:foreground :c-red}
        :modes {:normal {:foreground :fg}
                :insert {:foreground :b-green}
                :select {:foreground :b-yellow}
                :undotree {:foreground :b-magenta}
                :prompt {:foreground :b-cyan}}}
   :syntax {:comment {:foreground :com :italic true}
            :string {:foreground :b-blue :italic true}
            :string.escape {:foreground :c-blue}
            :string.special.symbol {:foreground :fg :italic true}
            :character {:foreground :b-blue}
            :number {:foreground :b-magenta}
            :boolean {:foreground :b-magenta}
            :constant {:foreground :c-magenta}
            :constant.builtin {:foreground :c-magenta :italic true}
            :variable {:foreground :fg}
            :variable.builtin {:foreground :fg :italic true}
            :function {:foreground :b-yellow}
            :function.macro {:foreground :b-green}
            :operator {:foreground :b-red}
            :keyword {:foreground :c-yellow}
            :keyword.function {:foreground :b-green}
            :label {:foreground :b-cyan}
            :module {:foreground :c-green}
            :namespace {:foreground :c-green}
            :punctuation {:foreground :d-yellow}
            :punctuation.delimiter {:foreground :c-red}
            :attribute {:foreground :b-green}
            :type {:foreground :c-cyan}
            :type.builtin {:foreground :c-cyan}}})

(koa/colorscheme/register :melange melange)
