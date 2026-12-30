package api

import (
	"regexp"
	"strings"
	"sync"
	"time"

	"github.com/gin-gonic/gin"
)

// Lampa authenticates the metadata request, but Android players receive
// only the URL. Caddy overwrites this header with the TCP peer address.
var playback sync.Map
var playQuery = regexp.MustCompile(`^link=([0-9a-fA-F]{40})&index=[0-9]+&play$`)

func grantPlayback(c *gin.Context, hash string) {
	ip := c.GetHeader("X-Playback-IP")
	if ip == "" || c.GetString(gin.AuthUserKey) == "" {
		return
	}
	now := time.Now()
	playback.Range(func(key, value any) bool {
		if now.After(value.(time.Time)) {
			playback.CompareAndDelete(key, value)
		}
		return true
	})
	playback.Store(ip+"/"+strings.ToLower(hash), now.Add(4*time.Hour))
}

func allowedPlayback(c *gin.Context) bool {
	match := playQuery.FindStringSubmatch(c.Request.URL.RawQuery)
	if match == nil {
		return false
	}
	until, ok := playback.Load(c.GetHeader("X-Playback-IP")+"/"+strings.ToLower(match[1]))
	return ok && time.Now().Before(until.(time.Time))
}
