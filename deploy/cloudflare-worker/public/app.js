(() => {
  const t = (key, vars) => (window.OpenUUI18n ? window.OpenUUI18n.t(key, vars) : key);
  const getSelfHostPrompt = () => t("self_host_prompt");

  let lastHealthMs = null;

  function renderHealthStatus() {
    const el = document.getElementById("footer-health");
    if (!el) return;
    if (lastHealthMs !== null) {
      el.innerHTML = `<span class="live-dot"></span>${t("footer.health_ok", { ms: lastHealthMs })}`;
    } else {
      el.textContent = t("footer.health");
    }
  }

  // 1. Subtle footer server online status check
  async function checkHealth() {
    const t0 = performance.now();
    try {
      const resp = await fetch("/health", { cache: "no-store" });
      if (!resp.ok) return;
      const data = await resp.json();
      const ms = Math.max(1, Math.round(performance.now() - t0));
      if (data && data.status === "ok") {
        lastHealthMs = ms;
        renderHealthStatus();
      }
    } catch {
      // Quiet fallback
    }
  }

  // 2. End-to-End Choreographed Mac Desktop Stage
  function initDesktopStage() {
    const stageViewport = document.getElementById("mac-stage-viewport");
    const wallpaper = document.getElementById("mac-wallpaper");
    const activeApp = document.getElementById("mac-active-name");
    const connectedTag = document.getElementById("mac-connected-tag");
    const segs = document.querySelectorAll(".seg-item");
    const wins = document.querySelectorAll(".app-win[data-win]");
    const dockIcons = document.querySelectorAll(".dock-app[data-win]");

    const stepsSingleWrap = document.getElementById("story-steps-single");
    const stepsLegacyWrap = document.getElementById("story-steps-legacy");
    const singlePills = document.querySelectorAll("#story-steps-single .story-pill");
    const legacyPills = document.querySelectorAll("#story-steps-legacy .story-pill");

    // OpenUU Launcher elements (Step 0 & Step 1)
    const winOpenUU = document.getElementById("win-openuu");
    const winChat = document.getElementById("win-chat");
    const ouuConnectPane = document.getElementById("ouu-connect-pane");
    const ouuPickerPane = document.getElementById("ouu-picker-pane");
    const ouuCodeBox = document.getElementById("ouu-code-box");
    const ouuCodeText = document.getElementById("ouu-code-text");
    const ouuCodeCaret = document.getElementById("ouu-code-caret");
    const ouuPwdBox = document.getElementById("ouu-pwd-box");
    const ouuPwdText = document.getElementById("ouu-pwd-text");
    const ouuPwdCaret = document.getElementById("ouu-pwd-caret");
    const ouuConnectBtn = document.getElementById("ouu-connect-btn");
    const ouuConnectLabel = document.getElementById("ouu-connect-label");
    const ouuPullWxBtn = document.getElementById("ouu-pull-wx-btn");

    // Drag & WeChat & Notes elements (Step 2 & Step 3)
    const cursor = document.getElementById("demo-cursor");
    const notif = document.getElementById("mac-notif");
    const ghost = document.getElementById("drag-ghost");
    const finderPhotoRow = document.getElementById("finder-photo-row");
    const wxDropZone = document.getElementById("wx-drop-zone");
    const wxDropMask = document.getElementById("wx-drop-mask");
    const wxSentPhoto = document.getElementById("wx-sent-photo");
    const wxSentText = document.getElementById("wx-sent-text");
    const wxSidebarPreview = document.getElementById("wx-sidebar-preview");
    const todoChk = document.getElementById("todo-photo-chk");
    const todoLine = document.getElementById("todo-photo-line");
    const dockWxBtn = document.getElementById("dock-wx-btn");
    const dockUnread = document.getElementById("dock-unread-dot");

    // Legacy Pain elements
    const legacyTinyTarget = document.getElementById("legacy-tiny-target");
    const legacySecondDock = document.getElementById("legacy-second-dock");
    const legacyLocalNotes = document.getElementById("legacy-local-notes");
    const legacyToast = document.getElementById("legacy-pain-toast");

    if (!wallpaper || !cursor) return;

    let timers = [];
    let currentMode = "single";
    let lastStageKey = "";

    function updateStageScale() {
      if (!stageViewport || !wallpaper) return;
      const availW = stageViewport.clientWidth;
      const key = `${availW}:${currentMode}`;
      if (key === lastStageKey) return;
      lastStageKey = key;

      const designW = 960;
      if (availW > 0 && availW < designW) {
        const s = availW / designW;
        wallpaper.style.width = `${designW}px`;
        wallpaper.style.transform = `scale(${s})`;
        wallpaper.style.transformOrigin = "top left";
        stageViewport.style.height = `${Math.round(wallpaper.offsetHeight * s)}px`;
        stageViewport.style.aspectRatio = "auto";
      } else {
        wallpaper.style.width = "";
        wallpaper.style.transform = "";
        wallpaper.style.transformOrigin = "";
        stageViewport.style.height = "";
        stageViewport.style.aspectRatio = "";
      }
    }

    updateStageScale();
    if (stageViewport && typeof ResizeObserver !== "undefined") {
      new ResizeObserver(() => requestAnimationFrame(updateStageScale)).observe(stageViewport);
    } else {
      window.addEventListener("resize", updateStageScale);
    }

    function clearTimers() {
      timers.forEach((id) => clearTimeout(id));
      timers = [];
    }

    function after(ms, fn) {
      const id = setTimeout(fn, ms);
      timers.push(id);
    }

    function focusWin(key) {
      wins.forEach((w) => {
        const match = w.getAttribute("data-win") === key;
        w.classList.toggle("is-focused", match);
        if (match && activeApp) {
          activeApp.textContent = w.getAttribute("data-label") || "OpenUU";
        }
      });
      dockIcons.forEach((d) => {
        d.classList.toggle("active", d.getAttribute("data-win") === key);
      });
    }

    function getRelativePos(el, rx = 0.5, ry = 0.5) {
      if (!el) return { x: 440, y: 220 };
      const base = wallpaper.getBoundingClientRect();
      const r = el.getBoundingClientRect();
      if (r.width === 0 && r.height === 0) return { x: 440, y: 220 };
      const scale = base.width / (wallpaper.offsetWidth || base.width) || 1;
      return {
        x: Math.round((r.left - base.left + r.width * rx) / scale),
        y: Math.round((r.top - base.top + r.height * ry) / scale),
      };
    }

    function moveCursorTo(el, rx = 0.5, ry = 0.5) {
      const { x, y } = getRelativePos(el, rx, ry);
      cursor.style.transform = `translate3d(${x}px, ${y}px, 0)`;
      return { x, y };
    }

    function clickPulse() {
      cursor.classList.remove("clicking");
      void cursor.offsetWidth;
      cursor.classList.add("clicking");
    }

    function setSingleStep(idx) {
      singlePills.forEach((p, i) => p.classList.toggle("active", i === idx));
    }

    function setLegacyStep(idx) {
      legacyPills.forEach((p, i) => p.classList.toggle("active", i === idx));
    }

    function resetToStep0State() {
      if (notif) notif.classList.remove("visible");
      if (ghost) {
        ghost.style.transition = "none";
        ghost.classList.remove("dragging");
      }
      if (finderPhotoRow) finderPhotoRow.classList.remove("dragging-src");
      if (wxDropMask) wxDropMask.classList.remove("over");
      if (wxSentPhoto) wxSentPhoto.classList.remove("sent");
      if (wxSentText) wxSentText.classList.remove("sent");
      if (wxSidebarPreview) wxSidebarPreview.textContent = t("wx.preview_init");
      if (todoChk) todoChk.classList.remove("done");
      if (todoLine) todoLine.classList.remove("completed-line");
      if (legacyToast) legacyToast.classList.remove("show");

      // OpenUU Launcher starts visible; WeChat starts unopened
      if (winOpenUU) winOpenUU.classList.remove("win-minimized");
      if (winChat) winChat.classList.add("win-unopened");
      if (ouuConnectPane) ouuConnectPane.classList.remove("hidden-pane");
      if (ouuPickerPane) ouuPickerPane.classList.add("hidden-pane");

      if (ouuCodeBox) ouuCodeBox.classList.remove("typing-focus");
      if (ouuPwdBox) ouuPwdBox.classList.remove("typing-focus");
      if (ouuCodeText) ouuCodeText.innerHTML = `<span class="ouu-placeholder">${t("ouu.code_ph")}</span>`;
      if (ouuPwdText) ouuPwdText.innerHTML = `<span class="ouu-placeholder">${t("ouu.pwd_ph")}</span>`;
      if (ouuCodeCaret) ouuCodeCaret.style.display = "none";
      if (ouuPwdCaret) ouuPwdCaret.style.display = "none";
      if (ouuConnectBtn) ouuConnectBtn.classList.remove("pressed");
      if (ouuConnectLabel) ouuConnectLabel.textContent = t("ouu.connect_btn");

      if (connectedTag) connectedTag.textContent = t("mac.connected_1");
      if (dockWxBtn) dockWxBtn.classList.add("dock-hidden");
      if (dockUnread) dockUnread.classList.add("cleared");
    }

    // Complete 4-Step Loop: OpenUU Connect -> Pick WeChat Window -> Drag Photo -> Check Todo
    function runSingleLoop() {
      clearTimers();
      if (currentMode !== "single") return;

      resetToStep0State();
      setSingleStep(0);
      focusWin("openuu");
      cursor.style.opacity = "1";

      // STEP 0: Type 9-digit code & password into OpenUU and click Connect
      after(250, () => {
        moveCursorTo(ouuCodeBox, 0.45, 0.5);
      });

      after(900, () => {
        clickPulse();
        if (ouuCodeBox) ouuCodeBox.classList.add("typing-focus");
        if (ouuCodeText) ouuCodeText.textContent = "";
        if (ouuCodeCaret) ouuCodeCaret.style.display = "inline-block";
      });

      const codeParts = (t("demo.code") || "996 007 886").split(/\s+/);
      const codeP1 = codeParts[0] || "996";
      const codeP2 = codeParts[1] ? `${codeP1} ${codeParts[1]}` : codeP1;
      const codeP3 = codeParts[2] ? `${codeP2} ${codeParts[2]}` : codeP2;

      after(1180, () => {
        if (ouuCodeText) ouuCodeText.textContent = codeP1;
      });
      after(1460, () => {
        if (ouuCodeText) ouuCodeText.textContent = codeP2;
      });
      after(1740, () => {
        if (ouuCodeText) ouuCodeText.textContent = codeP3;
      });

      after(2050, () => {
        moveCursorTo(ouuPwdBox, 0.42, 0.5);
      });

      after(2600, () => {
        clickPulse();
        if (ouuCodeBox) ouuCodeBox.classList.remove("typing-focus");
        if (ouuCodeCaret) ouuCodeCaret.style.display = "none";
        if (ouuPwdBox) ouuPwdBox.classList.add("typing-focus");
        if (ouuPwdText) ouuPwdText.textContent = "•••";
        if (ouuPwdCaret) ouuPwdCaret.style.display = "inline-block";
      });

      after(2950, () => {
        if (ouuPwdText) ouuPwdText.textContent = "••••••";
      });

      after(3250, () => {
        if (ouuPwdBox) ouuPwdBox.classList.remove("typing-focus");
        if (ouuPwdCaret) ouuPwdCaret.style.display = "none";
        moveCursorTo(ouuConnectBtn, 0.5, 0.5);
      });

      after(3900, () => {
        clickPulse();
        if (ouuConnectBtn) ouuConnectBtn.classList.add("pressed");
        if (ouuConnectLabel) ouuConnectLabel.textContent = t("ouu.connecting_btn");
      });

      // STEP 1: Connected! Pick "WeChat" to pull out as an independent local window
      after(4450, () => {
        setSingleStep(1);
        if (connectedTag) connectedTag.textContent = t("mac.connected_2");
        if (ouuConnectPane) ouuConnectPane.classList.add("hidden-pane");
        if (ouuPickerPane) ouuPickerPane.classList.remove("hidden-pane");
      });

      after(5050, () => {
        moveCursorTo(ouuPullWxBtn, 0.5, 0.5);
      });

      after(5900, () => {
        clickPulse();
        if (winOpenUU) winOpenUU.classList.add("win-minimized");
        if (winChat) winChat.classList.remove("win-unopened");
        if (dockWxBtn) dockWxBtn.classList.remove("dock-hidden");
        focusWin("chat");
      });

      // STEP 2: Drag photo directly from Office Mac Finder into Home Mac Chat
      let dragGrabOffset = { x: 42, y: 16 };
      let dragDestPos = { x: 440, y: 220 };
      after(6900, () => {
        setSingleStep(2);
        moveCursorTo(finderPhotoRow, 0.42, 0.55);
      });

      after(7750, () => {
        focusWin("files");
        clickPulse();
        const start = getRelativePos(finderPhotoRow, 0.42, 0.55);
        if (finderPhotoRow) finderPhotoRow.classList.add("dragging-src");
        if (ghost) {
          const ghostW = ghost.offsetWidth || 190;
          const ghostH = ghost.offsetHeight || 32;
          const stageW = wallpaper.clientWidth || 960;
          const startX = Math.max(12, Math.min(Math.round(start.x - 42), stageW - ghostW - 12));
          const startY = Math.round(start.y - ghostH / 2);
          dragGrabOffset = { x: start.x - startX, y: start.y - startY };

          ghost.style.transition = "none";
          ghost.style.transform = `translate3d(${startX}px, ${startY}px, 0) scale(0.92)`;
          void ghost.offsetWidth;
          ghost.style.transition = "transform 0.22s ease-out, opacity 0.16s ease";
          ghost.style.transform = `translate3d(${startX}px, ${startY}px, 0) scale(1) rotate(-2deg)`;
          ghost.classList.add("dragging");
        }
      });

      after(8050, () => {
        const dest = moveCursorTo(wxDropZone, 0.52, 0.48);
        if (ghost) {
          const ghostW = ghost.offsetWidth || 190;
          const stageW = wallpaper.clientWidth || 960;
          const destX = Math.max(12, Math.min(Math.round(dest.x - dragGrabOffset.x), stageW - ghostW - 12));
          const destY = Math.round(dest.y - dragGrabOffset.y);
          dragDestPos = { x: destX, y: destY };
          ghost.style.transition = "transform 0.82s cubic-bezier(0.25, 1, 0.35, 1), opacity 0.18s ease";
          ghost.style.transform = `translate3d(${destX}px, ${destY}px, 0) scale(1) rotate(-2deg)`;
        }
        if (wxDropMask) wxDropMask.classList.add("over");
      });

      after(9050, () => {
        clickPulse();
        if (finderPhotoRow) finderPhotoRow.classList.remove("dragging-src");
        if (ghost) {
          ghost.style.transition = "transform 0.18s ease-in, opacity 0.18s ease";
          ghost.style.transform = `translate3d(${dragDestPos.x}px, ${dragDestPos.y}px, 0) scale(0.92)`;
          ghost.classList.remove("dragging");
        }
        if (wxDropMask) wxDropMask.classList.remove("over");
        focusWin("chat");
        if (wxSentPhoto) wxSentPhoto.classList.add("sent");
        if (wxSidebarPreview) wxSidebarPreview.textContent = t("wx.preview_img");
      });

      after(9700, () => {
        if (wxSentText) wxSentText.classList.add("sent");
        if (wxSidebarPreview) wxSidebarPreview.textContent = t("wx.preview_sent");
      });

      // STEP 3: Glide over to Local Notes and check off the todo item
      after(10650, () => {
        setSingleStep(3);
        moveCursorTo(todoChk, 0.5, 0.5);
      });

      after(11550, () => {
        clickPulse();
        focusWin("notes");
        if (todoChk) todoChk.classList.add("done");
        if (todoLine) todoLine.classList.add("completed-line");
      });

      after(13850, runSingleLoop);
    }

    // Choreographed Loop 2: Traditional Nested Remote Desktop Pain Points
    function showLegacyToast(text, targetEl, offsetY = -38) {
      if (!legacyToast || !targetEl) return;
      const pos = getRelativePos(targetEl, 0.5, 0.35);
      const clampedX = Math.max(24, Math.min(pos.x - 120, wallpaper.clientWidth - 300));
      const clampedY = Math.max(44, pos.y + offsetY);
      legacyToast.textContent = text;
      legacyToast.style.left = `${clampedX}px`;
      legacyToast.style.top = `${clampedY}px`;
      legacyToast.classList.add("show");
    }

    function runLegacyLoop() {
      clearTimers();
      if (currentMode !== "legacy") return;

      if (ghost) ghost.classList.remove("dragging");
      if (legacyToast) legacyToast.classList.remove("show");
      if (activeApp) activeApp.textContent = t("legacy.active_name");
      cursor.style.opacity = "1";

      setLegacyStep(0);
      after(200, () => {
        moveCursorTo(legacyTinyTarget, 0.28, 0.36);
      });
      after(1000, () => {
        clickPulse();
        showLegacyToast(t("legacy.toast_0"), legacyTinyTarget, -18);
      });

      after(2800, () => {
        setLegacyStep(1);
        moveCursorTo(legacySecondDock, 0.5, 0.5);
      });
      after(3600, () => {
        clickPulse();
        showLegacyToast(t("legacy.toast_1"), legacySecondDock, -46);
      });

      after(5400, () => {
        setLegacyStep(2);
        moveCursorTo(legacyLocalNotes, 0.35, 0.42);
      });
      after(6200, () => {
        clickPulse();
        showLegacyToast(t("legacy.toast_2"), legacyLocalNotes, -16);
      });

      after(8200, runLegacyLoop);
    }

    function switchMode(mode) {
      currentMode = mode;
      segs.forEach((s) => s.classList.toggle("active", s.getAttribute("data-mode") === mode));
      wallpaper.setAttribute("data-mode", mode);
      if (stepsSingleWrap) stepsSingleWrap.style.display = mode === "single" ? "flex" : "none";
      if (stepsLegacyWrap) stepsLegacyWrap.style.display = mode === "legacy" ? "flex" : "none";
      updateStageScale();

      if (mode === "single") {
        runSingleLoop();
      } else {
        runLegacyLoop();
      }
    }

    // Clicking Dock icons or windows lets visitor explore interactively, then resumes
    dockIcons.forEach((d) => {
      d.addEventListener("click", () => {
        const key = d.getAttribute("data-win");
        if (!key) return;
        if (currentMode === "legacy") {
          switchMode("single");
          return;
        }
        clearTimers();
        if (key === "openuu") {
          if (winOpenUU) winOpenUU.classList.remove("win-minimized");
          if (winChat) winChat.classList.add("win-unopened");
        } else if (key === "chat") {
          if (winOpenUU) winOpenUU.classList.add("win-minimized");
          if (winChat) winChat.classList.remove("win-unopened");
        }
        focusWin(key);
        after(5000, () => {
          if (currentMode === "single") runSingleLoop();
        });
      });
    });

    segs.forEach((btn) => {
      btn.addEventListener("click", () => {
        const mode = btn.getAttribute("data-mode") || "single";
        switchMode(mode);
      });
    });

    const reducedMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
    if (!reducedMotion) {
      runSingleLoop();
    } else {
      cursor.style.display = "none";
      if (winOpenUU) winOpenUU.classList.add("win-minimized");
      if (winChat) winChat.classList.remove("win-unopened");
      if (dockWxBtn) dockWxBtn.classList.remove("dock-hidden");
      if (wxSentPhoto) wxSentPhoto.classList.add("sent");
      if (wxSentText) wxSentText.classList.add("sent");
      focusWin("chat");
    }

    window.addEventListener("openuu:langchange", () => {
      if (!reducedMotion) {
        if (currentMode === "single") runSingleLoop();
        else runLegacyLoop();
      } else {
        if (currentMode === "legacy" && activeApp) {
          activeApp.textContent = t("legacy.active_name");
        } else {
          const focused = document.querySelector(".app-win.is-focused[data-win]");
          if (focused && activeApp) {
            activeApp.textContent = focused.getAttribute("data-label") || "OpenUU";
          }
        }
      }
    });
  }

  // 3. Auto-detect visitor OS for primary download button
  let detectedOS = "macos";
  function renderOSButtons() {
    document.querySelectorAll(".dl-box[data-os]").forEach((box) => {
      const match = box.getAttribute("data-os") === detectedOS;
      box.classList.toggle("recommended", match);
      const tag = box.querySelector(".rec-tag");
      if (tag) tag.hidden = !match;
      const btn = box.querySelector("a.btn");
      if (btn) {
        btn.classList.toggle("btn-primary", match);
        btn.classList.toggle("btn-secondary", !match);
      }
    });

    const heroBtn = document.getElementById("hero-dl-btn");
    const heroLabel = document.getElementById("hero-dl-label");
    if (heroBtn && heroLabel) {
      heroLabel.textContent = t(`hero.dl.${detectedOS}`);
      heroBtn.setAttribute("data-dl-role", detectedOS);
      const target = document.querySelector(`a[data-dl-link="${detectedOS}"]`);
      if (target) heroBtn.href = target.href;
    }

    const heroMoreLink = document.getElementById("hero-more-link");
    if (heroMoreLink) {
      heroMoreLink.textContent =
        detectedOS === "macos" || detectedOS === "windows"
          ? t("hero.more.desktop")
          : t("hero.more.mobile");
    }
  }

  function detectOS() {
    const ua = navigator.userAgent || "";
    const platform = navigator.platform || "";
    const isIOS =
      /iPad|iPhone|iPod/i.test(ua) ||
      (platform === "MacIntel" && navigator.maxTouchPoints > 1);
    const isAndroid = /Android/i.test(ua);
    const isWindows = /Win/i.test(platform) || /Windows/i.test(ua);

    detectedOS = "macos";
    if (isAndroid) detectedOS = "android";
    else if (isIOS) detectedOS = "ios";
    else if (isWindows) detectedOS = "windows";

    renderOSButtons();
  }

  // 4. Keep download URLs & GitHub star badge synced
  async function syncRelease() {
    try {
      const repoResp = await fetch("https://api.github.com/repos/onekb/OpenUU", {
        headers: { Accept: "application/vnd.github+json" },
      });
      if (repoResp.ok) {
        const repo = await repoResp.json();
        const stars = Number(repo && repo.stargazers_count);
        if (Number.isFinite(stars) && stars > 0) {
          const formatted = stars >= 1000 ? `${(stars / 1000).toFixed(1)}k` : String(stars);
          document.querySelectorAll("[data-gh-stars]").forEach((el) => {
            el.textContent = `★ ${formatted}`;
            el.hidden = false;
          });
        }
      }
    } catch {
      // Optional star count badge
    }

    try {
      let resp = await fetch("/v1/latest-release").catch(() => null);
      if (!resp || !resp.ok) {
        resp = await fetch("https://api.github.com/repos/onekb/OpenUU/releases/latest", {
          headers: { Accept: "application/vnd.github+json" },
        });
      }
      if (!resp.ok) return;
      const rel = await resp.json();
      if (rel.tag_name) {
        document.querySelectorAll("[data-ver]").forEach((el) => {
          el.textContent = rel.tag_name;
        });
      }
      const assets = Array.isArray(rel.assets) ? rel.assets : [];
      const map = {
        macos: assets.find((a) => /\.dmg$/i.test(a.name)),
        windows:
          assets.find((a) => /windows.*setup\.exe$/i.test(a.name)) ||
          assets.find((a) => /windows.*\.(exe|msi)$/i.test(a.name)) ||
          assets.find((a) => /windows.*\.zip$/i.test(a.name)),
        "windows-zip": assets.find((a) => /windows.*\.zip$/i.test(a.name)),
        android: assets.find((a) => /\.apk$/i.test(a.name)),
        ios: assets.find((a) => /\.ipa$/i.test(a.name)),
      };
      Object.entries(map).forEach(([k, asset]) => {
        const url = asset ? asset.browser_download_url : null;
        if (!url) return;
        document.querySelectorAll(`a[data-dl-link="${k}"]`).forEach((a) => {
          a.href = url;
        });
        const heroBtn = document.getElementById("hero-dl-btn");
        if (heroBtn && heroBtn.getAttribute("data-dl-role") === k) {
          heroBtn.href = url;
        }
      });
    } catch {
      // Fallback to v0.7.17 built-in URLs
    }
  }

  // 5. Simple Copy Helper (language-aware)
  function bindCopy(id, getText, normalKey) {
    const btn = document.getElementById(id);
    if (!btn) return;
    let resetTimer = null;
    btn.addEventListener("click", async () => {
      const txt = getText();
      try {
        await navigator.clipboard.writeText(txt);
      } catch {
        const ta = document.createElement("textarea");
        ta.value = txt;
        ta.style.position = "fixed";
        ta.style.opacity = "0";
        document.body.appendChild(ta);
        ta.select();
        document.execCommand("copy");
        document.body.removeChild(ta);
      }
      btn.textContent = t("faq.copied");
      if (resetTimer) clearTimeout(resetTimer);
      resetTimer = setTimeout(() => {
        btn.textContent = t(normalKey);
        resetTimer = null;
      }, 2000);
    });
  }

  document.addEventListener("DOMContentLoaded", () => {
    if (window.OpenUUI18n) window.OpenUUI18n.init();

    const promptEl = document.getElementById("ai-prompt-box");
    const syncPrompt = () => {
      if (promptEl) promptEl.textContent = getSelfHostPrompt();
    };
    syncPrompt();

    initDesktopStage();
    detectOS();
    checkHealth();
    syncRelease();

    bindCopy("copy-xattr", () => "xattr -cr /Applications/OpenUU.app", "faq.copy_cmd");
    bindCopy("copy-prompt", () => getSelfHostPrompt(), "faq.copy_prompt");

    window.addEventListener("openuu:langchange", () => {
      syncPrompt();
      renderOSButtons();
      renderHealthStatus();
    });
  });
})();
