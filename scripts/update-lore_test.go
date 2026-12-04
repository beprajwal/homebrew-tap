package main

import (
	"strings"
	"testing"
)

func TestCompleteReleaseRequired(t *testing.T) {
	r := release{Tag: "v1.2.3"}
	manifest := ""
	hash := strings.Repeat("a", 64)
	for _, os := range []string{"darwin", "linux"} {
		for _, arch := range []string{"amd64", "arm64"} {
			name := "lore_1.2.3_" + os + "_" + arch + ".tar.gz"
			r.Assets = append(r.Assets, asset{Name: name, Size: 1, URL: "https://github.com/beprajwal/lore/releases/download/v1.2.3/" + name, Digest: "sha256:" + hash})
			manifest += hash + "  " + name + "\n"
		}
	}
	if text, err := render(r, []byte(manifest)); err != nil || !strings.Contains(text, `version "1.2.3"`) {
		t.Fatal(text, err)
	}
	if _, err := render(r, []byte(manifest+manifest)); err == nil {
		t.Fatal("duplicate manifest accepted")
	}
	bad := r
	bad.Assets = bad.Assets[:3]
	if _, err := render(bad, []byte(manifest)); err == nil {
		t.Fatal("partial release accepted")
	}
	bad = r
	bad.Draft = true
	if _, err := render(bad, []byte(manifest)); err == nil {
		t.Fatal("draft accepted")
	}
	bad = r
	bad.Tag = "v1.2.3/evil"
	if _, err := render(bad, []byte(manifest)); err == nil {
		t.Fatal("invalid version accepted")
	}
	r.Assets[0].Digest = "sha256:" + strings.Repeat("b", 64)
	if _, err := render(r, []byte(manifest)); err == nil {
		t.Fatal("wrong digest accepted")
	}
}
