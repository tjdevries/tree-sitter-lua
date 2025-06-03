package tree_sitter_lua_test

import (
	"testing"

	tree_sitter_lua "github.com/tjdevries/tree-sitter-lua/bindings/go"
	tree_sitter "github.com/tree-sitter/go-tree-sitter"
)

func TestCanLoadGrammar(t *testing.T) {
	language := tree_sitter.NewLanguage(tree_sitter_lua.Language())
	if language == nil {
		t.Errorf("Error loading Lua grammar")
	}
}
