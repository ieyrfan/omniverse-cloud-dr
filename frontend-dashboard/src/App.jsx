import React, { useState, useEffect, useRef } from 'react';
import { ShieldAlert, Terminal, Globe, Zap, Activity, Mic, MicOff, Rocket, Flame, ShieldCheck, Server, Database, CloudRain, Shield } from 'lucide-react';
import { LineChart, Line, YAxis, CartesianGrid, ResponsiveContainer, Tooltip } from 'recharts';
import GlobeMap from 'react-globe.gl';

const ARC_REL_LEN = 0.4;
const FLIGHT_TIME = 1000;

function App() {
  const globeEl = useRef();
  const [status, setStatus] = useState('healthy'); 
  const [logs, setLogs] = useState([
    "> [SYSTEM] Omniverse Core Online. All Systems Nominal.", 
    "> [WEB3] Ethereum Immutable Audit Trail Connected.",
    "> [VOICE] JARVIS Engine Standby. Awaiting voice command."
  ]);
  const [chartData, setChartData] = useState([]);
  const [arcsData, setArcsData] = useState([]);
  const [ringsData, setRingsData] = useState([]);
  const [listening, setListening] = useState(false);

  const US_COORDS = { lat: 38.90, lng: -77.03 };
  const EU_COORDS = { lat: 50.11, lng: 8.68 };
  const MY_COORDS = { lat: 3.1390, lng: 101.6869 }; // Kuala Lumpur, Malaysia

  useEffect(() => {
    setChartData(Array.from({ length: 20 }, (_, i) => ({ time: i, aws: Math.floor(Math.random() * 8) + 15, satellite: 0 })));
    
    // Focus Globe on Malaysia initially
    if (globeEl.current) {
      setTimeout(() => {
        globeEl.current.pointOfView({ lat: 3.14, lng: 101.69, altitude: 2.5 }, 2000);
      }, 500);
    }
  }, []);

  // Speech Recognition Setup
  useEffect(() => {
    const SpeechRecognition = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (SpeechRecognition) {
      const recognition = new SpeechRecognition();
      recognition.continuous = true;
      recognition.interimResults = false;

      recognition.onresult = (event) => {
        const last = event.results.length - 1;
        const command = event.results[last][0].transcript.toLowerCase();
        
        if (command.includes('jarvis') || command.includes('meltdown') || command.includes('nuke') || command.includes('orbit')) {
          addLog(`> [MICROPHONE] Voice Command: "${command}"`);
          if (status === 'healthy') {
            initiateTranscendenceProtocol();
          }
        }
      };

      if (listening) {
        recognition.start();
        addLog("> [JARVIS] Neural mics listening...");
      } else {
        recognition.stop();
      }

      return () => recognition.stop();
    }
  }, [listening, status]);

  // Traffic Arcs Logic
  useEffect(() => {
    if (status === 'healthy') {
      const interval = setInterval(() => {
        const arc1 = { startLat: MY_COORDS.lat, startLng: MY_COORDS.lng, endLat: US_COORDS.lat, endLng: US_COORDS.lng, color: ['#10b981', '#34d399'] }; // Emerald
        setArcsData(arcs => [...arcs, arc1]);
        setTimeout(() => setArcsData(arcs => arcs.filter(a => a !== arc1)), FLIGHT_TIME);
      }, 800);
      return () => clearInterval(interval);
    } else if (status === 'recovering' || status === 'healed') {
      const interval = setInterval(() => {
        const downlink = { startLat: MY_COORDS.lat, startLng: MY_COORDS.lng, endLat: EU_COORDS.lat, endLng: EU_COORDS.lng, color: ['#fbbf24', '#f59e0b'] }; // Amber
        setArcsData(arcs => [...arcs, downlink]);
        setTimeout(() => setArcsData(arcs => arcs.filter(a => a !== downlink)), FLIGHT_TIME);
      }, 500);
      return () => clearInterval(interval);
    }
  }, [status]);

  // Chart Update loop
  useEffect(() => {
    const interval = setInterval(() => {
      setChartData(prev => {
        const newData = [...prev.slice(1)];
        let awsLatency = 0, satLatency = 0;
        if (status === 'healthy') { awsLatency = Math.floor(Math.random() * 8) + 15; } 
        else if (status === 'failed' || status === 'recovering') { awsLatency = 999; } 
        else if (status === 'healed') { awsLatency = 999; satLatency = Math.floor(Math.random() * 20) + 80; } 
        newData.push({ time: new Date().getSeconds(), aws: awsLatency, satellite: satLatency });
        return newData;
      });
    }, 1000);
    return () => clearInterval(interval);
  }, [status]);

  const addLog = (msg) => setLogs(prev => [...prev.slice(-6), msg]);

  const initiateTranscendenceProtocol = () => {
    setStatus('failed');
    addLog("> [CRITICAL] HVAC IOT HACK DETECTED. SERVER RACKS AT 110°C.");
    addLog("> [PHYSICAL MELTDOWN] AWS US-East-1 Datacenter destroyed by fire.");
    
    setRingsData([{ lat: US_COORDS.lat, lng: US_COORDS.lng, color: '#ef4444', maxR: 25, propagationSpeed: 4, repeatPeriod: 0 }]);

    setTimeout(() => {
      setStatus('recovering');
      addLog("> [JARVIS] Terrestrial cables severed. Initiating Orbital Uplink.");
      addLog("> [KMS] Securing payload with Post-Quantum Cryptography.");
      
      if (globeEl.current) {
        globeEl.current.pointOfView({ lat: 50.11, lng: 8.68, altitude: 2.2 }, 2500); // Focus on Europe when orbiting
      }

      setTimeout(() => {
        addLog("> [AWS GROUND STATION] Connection established with LEO Satellites.");
        
        setTimeout(() => {
          setStatus('healed');
          addLog("> [SYSTEM] ORBITAL FAILOVER COMPLETE. EUROPEAN GCP ONLINE.");
          setRingsData([{ lat: EU_COORDS.lat, lng: EU_COORDS.lng, color: '#f59e0b', maxR: 8, propagationSpeed: 2, repeatPeriod: 1000 }]);
        }, 3000);
      }, 2500);
    }, 2000);
  };

  const getStatusConfig = () => {
    switch(status) {
      case 'healthy': return { color: 'emerald', text: 'TERRESTRIAL LINK OK', icon: <ShieldCheck size={40} className="text-emerald-400" /> };
      case 'failed': return { color: 'red', text: 'HARDWARE MELTDOWN', icon: <Flame size={40} className="text-red-500 animate-pulse" /> };
      case 'recovering': return { color: 'amber', text: 'ROUTING TO ORBIT...', icon: <Rocket size={40} className="text-amber-500 animate-bounce" /> };
      case 'healed': return { color: 'amber', text: 'ORBITAL SATELLITE SYNC', icon: <Globe size={40} className="text-amber-400 animate-pulse" /> };
    }
  };

  const currentStatus = getStatusConfig();

  return (
    <div className="min-h-screen bg-[#030712] text-slate-200 font-sans overflow-hidden flex flex-col absolute inset-0">
      
      {/* Background Animated Blobs for Glassmorphism effect */}
      <div className="absolute top-[-10%] left-[-10%] w-96 h-96 bg-purple-600/20 rounded-full mix-blend-screen filter blur-[100px] animate-pulse"></div>
      <div className="absolute top-[20%] right-[-10%] w-96 h-96 bg-emerald-600/20 rounded-full mix-blend-screen filter blur-[100px] animate-pulse"></div>
      <div className="absolute bottom-[-20%] left-[20%] w-96 h-96 bg-amber-600/20 rounded-full mix-blend-screen filter blur-[100px] animate-pulse"></div>

      {/* Top Navigation / HUD */}
      <header className="glass-header relative z-30 flex justify-between items-center px-8 py-5">
        <div className="flex items-center gap-4">
          <div className="relative flex h-12 w-12 items-center justify-center rounded-xl bg-gradient-to-br from-indigo-500 to-purple-600 shadow-lg shadow-purple-500/20">
            <Globe className="text-white" size={24} />
          </div>
          <div>
            <h1 className="text-2xl font-display font-bold tracking-tight text-white flex items-center gap-3">
              OMNIVERSE COMMAND
              <span className="px-2.5 py-0.5 rounded-full bg-white/10 text-xs font-mono text-slate-300 border border-white/10 backdrop-blur-md">V6.0</span>
            </h1>
            <p className="text-slate-400 font-mono text-[10px] tracking-[0.2em] uppercase mt-1">Post-Quantum KMS • LEO Uplink • Zero-Trust</p>
          </div>
        </div>
        
        <div className="flex items-center gap-4">
          {/* Voice Command Button */}
          <button 
            onClick={() => setListening(!listening)}
            className={`relative overflow-hidden px-5 py-2.5 rounded-lg font-mono text-xs font-bold tracking-wider flex items-center gap-2 transition-all duration-300 border ${
              listening 
                ? 'bg-emerald-500/10 text-emerald-400 border-emerald-500/50 shadow-[0_0_20px_rgba(16,185,129,0.3)]' 
                : 'bg-white/5 text-slate-400 border-white/10 hover:bg-white/10'
            }`}
          >
            {listening && <span className="absolute inset-0 bg-emerald-500/20 animate-pulse"></span>}
            {listening ? <Mic size={16} className="relative z-10" /> : <MicOff size={16} className="relative z-10" />}
            <span className="relative z-10">{listening ? 'LISTENING...' : 'VOICE ASSIST'}</span>
          </button>
          
          {/* Initiate Button */}
          <button 
            onClick={initiateTranscendenceProtocol}
            disabled={status !== 'healthy'}
            className={`group relative overflow-hidden px-6 py-2.5 rounded-lg font-display text-sm font-bold tracking-widest flex items-center gap-2 transition-all duration-500 border ${
              status === 'healthy' 
                ? 'bg-red-500/10 text-red-500 border-red-500/50 hover:bg-red-500 hover:text-white hover:shadow-[0_0_30px_rgba(239,68,68,0.6)] cursor-pointer' 
                : 'bg-white/5 text-slate-500 border-white/5 cursor-not-allowed'
            }`}
          >
            {status === 'healthy' ? <Flame size={18} className="group-hover:animate-bounce" /> : <ShieldAlert size={18} />}
            {status === 'healthy' ? 'PHYSICAL MELTDOWN' : 'PROTOCOL ACTIVE'}
          </button>
        </div>
      </header>

      {/* Main Content Area */}
      <div className="flex-1 relative flex">
        
        {/* Absolute Globe Background so it fills the screen always */}
        <div className="absolute inset-0 z-0 flex items-center justify-center opacity-80" style={{ paddingLeft: '20%' }}>
            <GlobeMap
              ref={globeEl}
              globeImageUrl="//unpkg.com/three-globe/example/img/earth-night.jpg"
              bumpImageUrl="//unpkg.com/three-globe/example/img/earth-topology.png"
              backgroundColor="rgba(0,0,0,0)"
              arcsData={arcsData}
              arcColor="color"
              arcDashLength={ARC_REL_LEN}
              arcDashGap={2}
              arcDashInitialGap={() => Math.random()}
              arcDashAnimateTime={FLIGHT_TIME}
              ringsData={ringsData}
              ringColor="color"
              ringMaxRadius="maxR"
              ringPropagationSpeed="propagationSpeed"
              ringRepeatPeriod="repeatPeriod"
            />
        </div>

        {/* Floating Overlay Stats & Controls */}
        <main className="relative z-20 flex p-6 w-full max-w-sm flex-col gap-6 h-full pointer-events-none">
          
          {/* Main Status Panel */}
          <div className="glass-panel p-6 relative group pointer-events-auto">
            <div className={`absolute inset-0 opacity-10 bg-gradient-to-br ${status === 'healthy' ? 'from-emerald-500 to-transparent' : status === 'healed' ? 'from-amber-500 to-transparent' : 'from-red-500 to-transparent'} transition-colors duration-1000`}></div>
            <div className="relative z-10 flex items-start justify-between">
              <div>
                <h2 className="font-mono text-xs text-slate-400 tracking-widest uppercase mb-1">System Integrity</h2>
                <div className={`text-2xl font-display font-bold glow-text-${currentStatus.color} text-${currentStatus.color}-400`}>
                  {currentStatus.text}
                </div>
              </div>
              <div className={`p-3 rounded-2xl bg-${currentStatus.color}-500/10 border border-${currentStatus.color}-500/20`}>
                {currentStatus.icon}
              </div>
            </div>

            {/* Micro Stats */}
            <div className="grid grid-cols-2 gap-4 mt-6 pt-6 border-t border-white/5">
              <div>
                <div className="text-slate-500 font-mono text-[10px] tracking-widest uppercase mb-1">Routing Mode</div>
                <div className="text-white font-medium flex items-center gap-2">
                  {status === 'healthy' ? <CloudRain size={14} className="text-blue-400"/> : <Rocket size={14} className="text-amber-400"/>}
                  {status === 'healthy' ? 'Terrestrial Fiber' : 'Orbital LEO'}
                </div>
              </div>
              <div>
                <div className="text-slate-500 font-mono text-[10px] tracking-widest uppercase mb-1">Encryption Layer</div>
                <div className="text-white font-medium flex items-center gap-2">
                  <Shield size={14} className="text-purple-400"/>
                  {status === 'healthy' ? 'AES-256-GCM' : 'Kyber-1024 (PQC)'}
                </div>
              </div>
            </div>
          </div>

          {/* AI Terminal Log */}
          <div className="glass-panel h-64 flex flex-col relative group pointer-events-auto">
            <div className="p-4 border-b border-white/5 flex items-center justify-between bg-white/[0.02]">
              <h2 className="font-mono text-[10px] text-slate-400 tracking-widest uppercase flex items-center gap-2">
                <Terminal size={14} /> JARVIS Audit Stream
              </h2>
              <div className="flex gap-1.5">
                <div className="w-2.5 h-2.5 rounded-full bg-slate-700"></div>
                <div className="w-2.5 h-2.5 rounded-full bg-slate-700"></div>
                <div className="w-2.5 h-2.5 rounded-full bg-emerald-500/50"></div>
              </div>
            </div>
            <div className="p-4 font-mono text-[11px] leading-relaxed flex-1 overflow-y-auto space-y-3">
                {logs.map((log, i) => (
                  <div 
                    key={i + log}
                    className={`transition-all duration-300
                    ${log.includes('CRITICAL') || log.includes('MELTDOWN') ? 'text-red-400 bg-red-500/10 p-2 rounded border border-red-500/20' : 
                      log.includes('JARVIS') || log.includes('ORBITAL') ? 'text-amber-400' : 
                      log.includes('QUANTUM') ? 'text-purple-400' : 'text-emerald-400'}
                  `}
                  >
                    {log}
                  </div>
                ))}
              {status !== 'healthy' && status !== 'healed' && <span className="animate-pulse text-slate-500">_</span>}
            </div>
          </div>

          {/* Telemetry Chart */}
          <div className="glass-panel h-56 flex flex-col pointer-events-auto">
            <div className="p-4 border-b border-white/5 bg-white/[0.02]">
              <h2 className="font-mono text-[10px] text-slate-400 tracking-widest uppercase flex items-center gap-2">
                <Activity size={14} /> Latency Telemetry (ms)
              </h2>
            </div>
            <div className="p-4 flex-1">
              <ResponsiveContainer width="100%" height="100%">
                <LineChart data={chartData}>
                  <CartesianGrid strokeDasharray="3 3" stroke="rgba(255,255,255,0.05)" vertical={false} />
                  <YAxis stroke="rgba(255,255,255,0.2)" fontSize={10} domain={[0, 150]} tickFormatter={(val) => `${val}ms`} width={40} axisLine={false} tickLine={false} />
                  <Tooltip 
                    contentStyle={{ backgroundColor: 'rgba(3,7,18,0.9)', border: '1px solid rgba(255,255,255,0.1)', borderRadius: '8px', fontSize: '12px' }}
                    itemStyle={{ color: '#fff' }}
                  />
                  <Line type="monotone" dataKey="aws" name="AWS East (Fiber)" stroke="#10b981" strokeWidth={2} dot={false} isAnimationActive={false} />
                  <Line type="monotone" dataKey="satellite" name="GCP Europe (LEO)" stroke="#f59e0b" strokeWidth={2} dot={false} isAnimationActive={false} />
                </LineChart>
              </ResponsiveContainer>
            </div>
          </div>
        </main>

        {/* Floating KPI Overlays (Bottom Right) */}
        <div className="absolute bottom-6 right-6 z-10 flex gap-4 pointer-events-none">
          <div className="glass-panel bg-black/60 px-5 py-3 border-white/10 backdrop-blur-md">
            <div className="text-slate-500 font-mono text-[10px] uppercase tracking-wider mb-1">RTO Target</div>
            <div className="font-display font-bold text-white text-xl">0s (Auto)</div>
          </div>
          <div className="glass-panel bg-black/60 px-5 py-3 border-white/10 backdrop-blur-md">
            <div className="text-slate-500 font-mono text-[10px] uppercase tracking-wider mb-1">RPO Target</div>
            <div className="font-display font-bold text-white text-xl">0 bytes</div>
          </div>
        </div>

      </div>
    </div>
  );
}

export default App;
