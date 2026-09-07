import 'package:flutter/material.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/youv_ui.dart';
import '../../data/agora_permissions.dart';

class VideoCallPage extends StatefulWidget {
  const VideoCallPage({
    super.key,
    required this.channelName,
    this.token,
    this.title = 'Video consultation',
    this.doctorName = 'Doctor',
  });

  final String channelName;
  final String? token;
  final String title;
  final String doctorName;

  @override
  State<VideoCallPage> createState() => _VideoCallPageState();
}

class _VideoCallPageState extends State<VideoCallPage> {
  RtcEngine? _engine;
  bool _joining = true;
  bool _joined = false;
  bool _muted = false;
  bool _videoOff = false;
  bool _speakerOn = true;
  int? _remoteUid;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initAgora());
  }

  Future<void> _initAgora() async {
    final appId = AppConfig.agoraAppId;
    if (appId.isEmpty || appId.contains('your_agora')) {
      setState(() {
        _joining = false;
        _error =
            'Agora App ID is missing. Add AGORA_APP_ID to your .env file.';
      });
      return;
    }

    final ok = await AgoraPermissions.requestCameraAndMic();
    if (!ok) {
      if (!mounted) return;
      setState(() {
        _joining = false;
        _error = 'Camera and microphone permission is required.';
      });
      return;
    }

    try {
      final engine = createAgoraRtcEngine();
      await engine.initialize(
        RtcEngineContext(
          appId: appId,
          channelProfile: ChannelProfileType.channelProfileCommunication,
        ),
      );

      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            if (!mounted) return;
            setState(() {
              _joining = false;
              _joined = true;
            });
          },
          onUserJoined: (connection, remoteUid, elapsed) {
            if (!mounted) return;
            setState(() => _remoteUid = remoteUid);
          },
          onUserOffline: (connection, remoteUid, reason) {
            if (!mounted) return;
            if (_remoteUid == remoteUid) {
              setState(() => _remoteUid = null);
            }
          },
          onError: (err, msg) {
            if (!mounted) return;
            setState(() {
              _joining = false;
              _error = msg.isNotEmpty ? msg : err.toString();
            });
          },
        ),
      );

      await engine.enableVideo();
      await engine.startPreview();
      await engine.setDefaultAudioRouteToSpeakerphone(true);

      final token = (widget.token ?? AppConfig.agoraTempToken).trim();
      await engine.joinChannel(
        token: token,
        channelId: widget.channelName,
        uid: 0,
        options: const ChannelMediaOptions(
          autoSubscribeAudio: true,
          autoSubscribeVideo: true,
          publishCameraTrack: true,
          publishMicrophoneTrack: true,
          clientRoleType: ClientRoleType.clientRoleBroadcaster,
        ),
      );

      if (!mounted) return;
      setState(() => _engine = engine);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _joining = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _leave() async {
    final engine = _engine;
    _engine = null;
    try {
      await engine?.leaveChannel();
      await engine?.release();
    } catch (_) {}
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _toggleMute() async {
    final next = !_muted;
    await _engine?.muteLocalAudioStream(next);
    if (!mounted) return;
    setState(() => _muted = next);
  }

  Future<void> _toggleVideo() async {
    final next = !_videoOff;
    await _engine?.muteLocalVideoStream(next);
    if (!mounted) return;
    setState(() => _videoOff = next);
  }

  Future<void> _toggleSpeaker() async {
    final next = !_speakerOn;
    await _engine?.setEnableSpeakerphone(next);
    if (!mounted) return;
    setState(() => _speakerOn = next);
  }

  Future<void> _switchCamera() async {
    await _engine?.switchCamera();
  }

  @override
  void dispose() {
    final engine = _engine;
    _engine = null;
    engine?.leaveChannel();
    engine?.release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1012),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(child: _buildRemoteView()),
            Positioned(
              right: 16,
              top: 72,
              child: _buildLocalPreview(),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: 12,
              child: _HeaderBar(
                title: widget.title,
                subtitle: widget.doctorName,
                onClose: _leave,
              ),
            ),
            if (_joining)
              const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Colors.white),
                    SizedBox(height: 14),
                    Text(
                      'Connecting…',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            if (_error != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, color: AppColors.error),
                        const SizedBox(height: 10),
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: YouvText.meta(context),
                        ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed: _leave,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryDeep,
                          ),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: _CallControls(
                muted: _muted,
                videoOff: _videoOff,
                speakerOn: _speakerOn,
                onMute: _toggleMute,
                onVideo: _toggleVideo,
                onSpeaker: _toggleSpeaker,
                onSwitchCamera: _switchCamera,
                onEnd: _leave,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoteView() {
    final engine = _engine;
    if (engine == null || _remoteUid == null) {
      return Container(
        color: const Color(0xFF241618),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: AppColors.primaryDeep.withValues(alpha: 0.35),
              child: const Icon(Icons.person, color: Colors.white, size: 42),
            ),
            const SizedBox(height: 14),
            Text(
              _joined
                  ? 'Waiting for ${widget.doctorName}…'
                  : 'Preparing call…',
              style: const TextStyle(color: Colors.white70, fontSize: 15),
            ),
          ],
        ),
      );
    }

    return AgoraVideoView(
      controller: VideoViewController.remote(
        rtcEngine: engine,
        canvas: VideoCanvas(uid: _remoteUid),
        connection: RtcConnection(channelId: widget.channelName),
      ),
    );
  }

  Widget _buildLocalPreview() {
    final engine = _engine;
    if (engine == null) return const SizedBox.shrink();

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: 112,
        height: 160,
        color: Colors.black,
        child: _videoOff
            ? const ColoredBox(
                color: Color(0xFF3A2A2E),
                child: Center(
                  child: Icon(Icons.videocam_off, color: Colors.white70),
                ),
              )
            : AgoraVideoView(
                controller: VideoViewController(
                  rtcEngine: engine,
                  canvas: const VideoCanvas(uid: 0),
                ),
              ),
      ),
    );
  }
}

class _HeaderBar extends StatelessWidget {
  const _HeaderBar({
    required this.title,
    required this.subtitle,
    required this.onClose,
  });

  final String title;
  final String subtitle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 16,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close_rounded, color: Colors.white),
        ),
      ],
    );
  }
}

class _CallControls extends StatelessWidget {
  const _CallControls({
    required this.muted,
    required this.videoOff,
    required this.speakerOn,
    required this.onMute,
    required this.onVideo,
    required this.onSpeaker,
    required this.onSwitchCamera,
    required this.onEnd,
  });

  final bool muted;
  final bool videoOff;
  final bool speakerOn;
  final VoidCallback onMute;
  final VoidCallback onVideo;
  final VoidCallback onSpeaker;
  final VoidCallback onSwitchCamera;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _CtrlBtn(
            icon: muted ? Icons.mic_off_rounded : Icons.mic_rounded,
            label: muted ? 'Unmute' : 'Mute',
            onTap: onMute,
          ),
          _CtrlBtn(
            icon: videoOff ? Icons.videocam_off_rounded : Icons.videocam_rounded,
            label: videoOff ? 'Camera' : 'Stop',
            onTap: onVideo,
          ),
          _CtrlBtn(
            icon: Icons.call_end_rounded,
            label: 'End',
            danger: true,
            onTap: onEnd,
          ),
          _CtrlBtn(
            icon: speakerOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            label: 'Speaker',
            onTap: onSpeaker,
          ),
          _CtrlBtn(
            icon: Icons.cameraswitch_rounded,
            label: 'Flip',
            onTap: onSwitchCamera,
          ),
        ],
      ),
    );
  }
}

class _CtrlBtn extends StatelessWidget {
  const _CtrlBtn({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: danger ? const Color(0xFFE53935) : Colors.white24,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 52,
              height: 52,
              child: Icon(icon, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 10),
        ),
      ],
    );
  }
}
