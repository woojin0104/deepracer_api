#카메라 해상도 변경 480 x 360 -> 160 x 120
sudo sed -i 's/var VIDEO_WIDTH = 480;/var VIDEO_WIDTH = 160;/g; s/var VIDEO_HEIGHT = 360;/var VIDEO_HEIGHT = 120;/g' /opt/aws/deepracer/lib/device_console/static/bundle.js

#키보드 단축키로 속도 제어 (+ : 속도 증가 / - : 속도 감소)
sudo sed -i 's/_this.decreaseBtnClick = function () {/_this.handleKeyDown = function (e) { if (e.key === "+") { _this.increaseBtnClick(); } else if (e.key === "-") { _this.decreaseBtnClick(); } }; _this.decreaseBtnClick = function () {/' /opt/aws/deepracer/lib/device_console/static/bundle.js && sudo sed -i 's/RangeBtnInput.prototype.componentWillReceiveProps = function (nextProps) {/RangeBtnInput.prototype.componentDidMount = function () { var _this = this; window.addEventListener("keydown", this.handleKeyDown); }; RangeBtnInput.prototype.componentWillUnmount = function () { window.removeEventListener("keydown", this.handleKeyDown); }; RangeBtnInput.prototype.componentWillReceiveProps = function (nextProps) {/' /opt/aws/deepracer/lib/device_console/static/bundle.js

#백엔드 restart API 추가
sudo sed -i '/^DEVICE_INFO_API_BLUEPRINT = Blueprint/a\\n\n@DEVICE_INFO_API_BLUEPRINT.route("/api/restart_service", methods=["GET", "POST"])\ndef restart_service():\n    """API to restart deepracer-core service."""\n    import subprocess\n    try:\n        subprocess.Popen(["sudo", "systemctl", "restart", "deepracer-core"])\n        return jsonify({"success": True})\n    except Exception as ex:\n        return jsonify({"success": False, "reason": str(ex)})' /opt/aws/deepracer/lib/webserver_pkg/lib/python3.8/site-packages/webserver_pkg/device_info_api.py

#노드 재부팅 버튼 추가
sudo sed -i 's|react_default.a.createElement(button_button, { text: "Logout", href: "/logout" })|react_default.a.createElement(button_button, { text: "Restart", onClick: function() { if(confirm("Restart DeepRacer service?")) { fetch("/api/restart_service").then(function() { alert("Service restarting... Page will reload in 10 seconds."); setTimeout(function() { location.reload(); }, 10000); }); } } }), react_default.a.createElement(button_button, { text: "Logout", href: "/logout" })|' /opt/aws/deepracer/lib/device_console/static/bundle.js

sudo systemctl restart deepracer-core