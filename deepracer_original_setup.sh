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