// Update the Lore cask only from a complete published stable GitHub release.
package main

import (
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"os"
	"path/filepath"
	"regexp"
	"strings"
	"time"
)

var versionPattern = regexp.MustCompile(`^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)$`)
var checksumPattern = regexp.MustCompile(`^[a-fA-F0-9]{64}$`)

type asset struct {
	Name   string `json:"name"`
	URL    string `json:"browser_download_url"`
	Size   int64  `json:"size"`
	Digest string `json:"digest"`
}
type release struct {
	Tag        string  `json:"tag_name"`
	Draft      bool    `json:"draft"`
	Prerelease bool    `json:"prerelease"`
	Assets     []asset `json:"assets"`
}

func fetch(url string) ([]byte, error) {
	client := &http.Client{Timeout: 30 * time.Second}
	r, err := client.Get(url)
	if err != nil {
		return nil, err
	}
	defer r.Body.Close()
	if r.StatusCode != 200 {
		return nil, fmt.Errorf("upstream HTTP %d", r.StatusCode)
	}
	b, err := io.ReadAll(io.LimitReader(r.Body, 1<<20+1))
	if len(b) > 1<<20 {
		return nil, errors.New("upstream metadata too large")
	}
	return b, err
}
func render(r release, manifest []byte) (string, error) {
	if !versionPattern.MatchString(r.Tag) || r.Draft || r.Prerelease {
		return "", errors.New("not a published stable release")
	}
	version := strings.TrimPrefix(r.Tag, "v")
	prefix := "https://github.com/beprajwal/lore/releases/download/" + r.Tag + "/"
	hashes := map[string]string{}
	for _, line := range strings.Split(string(manifest), "\n") {
		fields := strings.Fields(line)
		if len(fields) == 0 {
			continue
		}
		if len(fields) != 2 || !checksumPattern.MatchString(fields[0]) {
			return "", errors.New("invalid checksum manifest")
		}
		name := strings.TrimPrefix(fields[1], "*")
		if _, exists := hashes[name]; exists {
			return "", errors.New("duplicate checksum")
		}
		hashes[name] = strings.ToLower(fields[0])
	}
	assets := map[string]asset{}
	for _, a := range r.Assets {
		if _, exists := assets[a.Name]; exists {
			return "", errors.New("duplicate asset")
		}
		assets[a.Name] = a
	}
	text := "# Generated from a complete published Lore release.\ncask \"lore\" do\n  version \"" + version + "\"\n"
	for _, platform := range []struct{ stanza, os string }{{"on_macos", "darwin"}, {"on_linux", "linux"}} {
		text += "\n  " + platform.stanza + " do\n"
		for _, arch := range []struct{ stanza, arch string }{{"on_arm", "arm64"}, {"on_intel", "amd64"}} {
			name := "lore_" + version + "_" + platform.os + "_" + arch.arch + ".tar.gz"
			hash, ok := hashes[name]
			a, exists := assets[name]
			if !ok || !exists || a.Size <= 0 || a.URL != prefix+name {
				return "", errors.New("release is missing a complete expected archive")
			}
			if a.Digest != "" && a.Digest != "sha256:"+hash {
				return "", errors.New("asset digest disagrees with manifest")
			}
			text += "    " + arch.stanza + " do\n      sha256 \"" + hash + "\"\n      url \"" + prefix + "lore_#{version}_" + platform.os + "_" + arch.arch + ".tar.gz\"\n    end\n"
		}
		text += "  end\n"
	}
	text += "\n  name \"lore\"\n  desc \"Local source-backed knowledge and decision history for people and coding agents\"\n  homepage \"https://github.com/beprajwal/lore\"\n\n  livecheck do\n    skip \"Updated from published releases by this tap.\"\n  end\n\n  binary \"lore\"\n  zap :not_required\nend\n"
	return text, nil
}
func run() error {
	body, err := fetch("https://api.github.com/repos/beprajwal/lore/releases/latest")
	if err != nil {
		return err
	}
	var r release
	if err = json.Unmarshal(body, &r); err != nil {
		return err
	}
	if !versionPattern.MatchString(r.Tag) {
		return errors.New("invalid release tag")
	}
	url := "https://github.com/beprajwal/lore/releases/download/" + r.Tag + "/checksums.txt"
	found := false
	for _, a := range r.Assets {
		if a.Name == "checksums.txt" && a.URL == url && a.Size > 0 {
			found = true
		}
	}
	if !found {
		return errors.New("release checksum manifest unavailable")
	}
	manifest, err := fetch(url)
	if err != nil {
		return err
	}
	text, err := render(r, manifest)
	if err != nil {
		return err
	}
	target := "Casks/lore.rb"
	if info, err := os.Lstat(target); err == nil && info.Mode()&os.ModeSymlink != 0 {
		return errors.New("refusing symlink cask")
	}
	old, err := os.ReadFile(target)
	if err != nil && !os.IsNotExist(err) {
		return err
	}
	if string(old) == text {
		fmt.Println("Lore cask already current")
		return nil
	}
	// Never downgrade a tap if upstream latest metadata temporarily regresses.
	oldVersion := regexp.MustCompile(`(?m)^  version "([0-9]+\.[0-9]+\.[0-9]+)"`).FindStringSubmatch(string(old))
	if len(oldVersion) > 1 {
		var a, b [3]int
		fmt.Sscanf(oldVersion[1], "%d.%d.%d", &a[0], &a[1], &a[2])
		fmt.Sscanf(strings.TrimPrefix(r.Tag, "v"), "%d.%d.%d", &b[0], &b[1], &b[2])
		for i := range a {
			if a[i] > b[i] {
				return errors.New("refusing release downgrade")
			}
			if a[i] < b[i] {
				break
			}
		}
	}
	if err = os.MkdirAll(filepath.Dir(target), 0755); err != nil {
		return err
	}
	f, err := os.CreateTemp(filepath.Dir(target), ".lore-*")
	if err != nil {
		return err
	}
	defer os.Remove(f.Name())
	if err = f.Chmod(0644); err == nil {
		_, err = f.WriteString(text)
	}
	if err == nil {
		err = f.Sync()
	}
	closeErr := f.Close()
	if err == nil {
		err = closeErr
	}
	if err != nil {
		return err
	}
	if err = os.Rename(f.Name(), target); err != nil {
		return err
	}
	fmt.Println("Updated Lore cask to", r.Tag)
	return nil
}
func main() {
	if err := run(); err != nil {
		fmt.Fprintln(os.Stderr, "Lore cask update:", err)
		os.Exit(1)
	}
}
