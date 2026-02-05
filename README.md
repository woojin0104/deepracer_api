# DeepRacer API 커스텀 설정

DeepRacer 웹 콘솔 커스터마이징을 위한 설정 코드 모음

## 파일 설명

### deepracer_setup.sh

DeepRacer에 SSH 접속 후 실행할 설정 코드 (복붙용)

**적용되는 기능:**
- 카메라 해상도 변경: `480 x 360` → `160 x 120`
- 키보드 단축키 속도 제어: `+` 속도 증가 / `-` 속도 감소
- 백엔드 restart API 추가: `/api/restart_service`
- 웹 콘솔에 Restart 버튼 추가

### deepracer_original_setup.sh

위 설정을 원래대로 복구하는 코드 (복붙용)

### bundle.js

`/opt/aws/deepracer/lib/device_console/static/bundle.js` 원본 백업

### device_info_api.py

`/opt/aws/deepracer/lib/webserver_pkg/lib/python3.8/site-packages/webserver_pkg/device_info_api.py` 원본 백업

## 사용법

### 설정 적용

DeepRacer SSH 접속 후 아래 내용 복붙:

```bash
#카메라 해상도 변경 480 x 360 -> 160 x 120
sudo sed -i 's/var VIDEO_WIDTH = 480;/var VIDEO_WIDTH = 160;/g; s/var VIDEO_HEIGHT = 360;/var VIDEO_HEIGHT = 120;/g' /opt/aws/deepracer/lib/device_console/static/bundle.js

#키보드 단축키로 속도 제어 (+ : 속도 증가 / - : 속도 감소)
sudo sed -i 's/_this.decreaseBtnClick = function () {/_this.handleKeyDown = function (e) { if (e.key === "+") { _this.increaseBtnClick(); } else if (e.key === "-") { _this.decreaseBtnClick(); } }; _this.decreaseBtnClick = function () {/' /opt/aws/deepracer/lib/device_console/static/bundle.js && sudo sed -i 's/RangeBtnInput.prototype.componentWillReceiveProps = function (nextProps) {/RangeBtnInput.prototype.componentDidMount = function () { var _this = this; window.addEventListener("keydown", this.handleKeyDown); }; RangeBtnInput.prototype.componentWillUnmount = function () { window.removeEventListener("keydown", this.handleKeyDown); }; RangeBtnInput.prototype.componentWillReceiveProps = function (nextProps) {/' /opt/aws/deepracer/lib/device_console/static/bundle.js

#백엔드 restart API 추가
sudo sed -i '/^DEVICE_INFO_API_BLUEPRINT = Blueprint/a\\n\n@DEVICE_INFO_API_BLUEPRINT.route("/api/restart_service", methods=["GET", "POST"])\ndef restart_service():\n    """API to restart deepracer-core service."""\n    import subprocess\n    try:\n        subprocess.Popen(["sudo", "systemctl", "restart", "deepracer-core"])\n        return jsonify({"success": True})\n    except Exception as ex:\n        return jsonify({"success": False, "reason": str(ex)})' /opt/aws/deepracer/lib/webserver_pkg/lib/python3.8/site-packages/webserver_pkg/device_info_api.py

#노드 재부팅 버튼 추가
sudo sed -i 's|react_default.a.createElement(button_button, { text: "Logout", href: "/logout" })|react_default.a.createElement(button_button, { text: "Restart", onClick: function() { if(confirm("Restart DeepRacer service?")) { fetch("/api/restart_service").then(function() { alert("Service restarting... Page will reload in 10 seconds."); setTimeout(function() { location.reload(); }, 10000); }); } } }), react_default.a.createElement(button_button, { text: "Logout", href: "/logout" })|' /opt/aws/deepracer/lib/device_console/static/bundle.js

sudo systemctl restart deepracer-core
```

### 설정 복구

DeepRacer SSH 접속 후 아래 내용 복붙:

```bash
# 카메라 복구
sudo sed -i 's/var VIDEO_WIDTH = [0-9]*;/var VIDEO_WIDTH = 480;/g; s/var VIDEO_HEIGHT = [0-9]*;/var VIDEO_HEIGHT = 360;/g' /opt/aws/deepracer/lib/device_console/static/bundle.js

# 키보드 단축키로 속도 제어 제거
sudo sed -i 's/_this.handleKeyDown = function (e) { if (e.key === "+") { _this.increaseBtnClick(); } else if (e.key === "-") { _this.decreaseBtnClick(); } }; _this.decreaseBtnClick = function () {/_this.decreaseBtnClick = function () {/' /opt/aws/deepracer/lib/device_console/static/bundle.js && sudo sed -i 's/RangeBtnInput.prototype.componentDidMount = function () { var _this = this; window.addEventListener("keydown", this.handleKeyDown); }; RangeBtnInput.prototype.componentWillUnmount = function () { window.removeEventListener("keydown", this.handleKeyDown); }; RangeBtnInput.prototype.componentWillReceiveProps = function (nextProps) {/RangeBtnInput.prototype.componentWillReceiveProps = function (nextProps) {/' /opt/aws/deepracer/lib/device_console/static/bundle.js

# 백엔드 restart API 제거 (단순화)
sudo sed -i '/@DEVICE_INFO_API_BLUEPRINT.route("\/api\/restart_service"/,/return jsonify({"success": False, "reason": str(ex)})/d' /opt/aws/deepracer/lib/webserver_pkg/lib/python3.8/site-packages/webserver_pkg/device_info_api.py

# 프론트엔드 Restart 버튼 제거
sudo sed -i 's|react_default.a.createElement(button_button, { text: "Restart", onClick: function() { if(confirm("Restart DeepRacer service?")) { fetch("/api/restart_service").then(function() { alert("Service restarting... Page will reload in 10 seconds."); setTimeout(function() { location.reload(); }, 10000); }); } } }), react_default.a.createElement(button_button, { text: "Logout", href: "/logout" })|react_default.a.createElement(button_button, { text: "Logout", href: "/logout" })|' /opt/aws/deepracer/lib/device_console/static/bundle.js

# 서비스 재시작
sudo systemctl restart deepracer-core
```

또는 `bundle.js`, `device_info_api.py` 원본 파일로 직접 교체
