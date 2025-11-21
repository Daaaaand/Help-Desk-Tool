import React, { useState, useEffect } from 'react';
import { 
  Code, 
  Server, 
  Shield, 
  Github, 
  Linkedin, 
  Mail, 
  ExternalLink, 
  Menu, 
  X,
  ChevronRight,
  ChevronLeft,
  Terminal,
  Database,
  Cpu,
  ArrowLeft,
  CheckCircle
} from 'lucide-react';

// --- DATOS ENRIQUECIDOS ---

const skillsDetails = {
  infra: {
    title: "Infraestructura y sysadmin",
    icon: <Server size={48} />,
    description: "La infraestructuras es la columna vertebral de cualquier servicio. He estado en contacto físico y remoto en infraestructuras de redes y Data Centers importantes (WTC, UPM, Zonamerica, etc). He administrado SQL Server, he realizado migraciones de servidores y SQL, y además sé sobre arquitectura y prácticas para SQL como diccionarios, DER y normalización, además de realizar queries y creacion de BD. Por otro lado, he trabajado con Windows Server y Active Directory. He escrito scripts en CMD para gestion de redes y en Powershell para automatizar tareas, además sé bash scripting avanzado en Linux",
    modules: [
      "Diseño de Redes Seguras",
      "Administración y mantenimiento de servidores Windows y Linux",
      "Bash scripting y PowerShell para automatización de tareas",
      "Administración de SQL Server",
      "Mantenimiento IT"
    ],
    tools: ["Networking", "IT", "Windows Server & AD", "Linux", "SQL", "Script"]
  },
  sec: {
    title: "Python & Ciberseguridad",
    icon: <Shield size={48} />,
    description: "No solo protejo sistemas, los entiendo desde la perspectiva del atacante. Mi experiencia en seguridad ofensiva me permite blindar aplicaciones desde la fase de diseño (Shift Left Security), asegurando que los datos críticos permanezcan privados.",
    modules: [
      "Análisis de Vulnerabilidades y Pentesting",
      "Hardening de Servidores y Contenedores",
      "Implementación de OAuth2/OIDC",
      "Auditoría de Código Seguro",
      "Gestión de Incidentes y Forense Digital"
    ],
    tools: ["Kali Linux", "Burp Suite", "Metasploit", "Python Security", "OWASP ZAP", "Wireshark"]
  },
  web: {
    title: "Desarrollo Web Full-Stack",
    icon: <Code size={48} />,
    description: "Me especializo en construir aplicaciones complejas, escalables y mantenibles. Para Front-End utilizo esencialmente React, también he usado SASS. Como Backend, actualmente uso Node.JS o Python, he usado mucho PHP con Laravel. He realizado proyectos personales en donde he usado el patron de diseño MVC, además he realizado POO con Java y con Javascript. He usado PHP para aplicación web CRUD usando MySQL. También he realizado un proyecto de aplicación nativa con Electron. Uso Figma para diseño UI/UIX de nivel medio.",
    modules: [
      "Modelo de diseño MVC",
      "Gestión de Estado Global (Redux/Zustand/Context)",
      "Optimización de Rendimiento (Core Web Vitals)",
      "Integración de APIs REST y GraphQL",
      "Testing Automatizado (Jest/Cypress)"
    ],
    tools: ["React", "SQL & NoSQL", "PHP Laravel", "Node.js", "Python"]
  },
};

const projectsData = [
  {
    id: 1,
    title: "E-Commerce Dashboard",
    category: "Web",
    tech: ["React", "Node.js", "MongoDB"],
    description: "Panel de administración completo con gestión de inventario en tiempo real y analíticas de ventas.",
    fullDescription: "Este proyecto nació de la necesidad de un cliente de visualizar sus ventas en tiempo real a través de múltiples canales. La arquitectura se basa en microservicios para separar la lógica de ingestión de datos de la capa de presentación.",
    challenges: "El principal reto fue manejar la concurrencia de actualizaciones de inventario durante picos de tráfico (Black Friday). Se implementó un sistema de colas con Redis para serializar las transacciones críticas.",
    results: "Reducción del 40% en errores de stock y mejora de 200ms en la carga inicial del dashboard.",
    image: "https://images.unsplash.com/photo-1460925895917-afdab827c52f?auto=format&fit=crop&w=800&q=80"
  },
  {
    id: 2,
    title: "Infraestructura Cloud Segura",
    category: "Infraestructura",
    tech: ["AWS", "Terraform", "Docker"],
    description: "Despliegue automatizado de microservicios utilizando orquestación de contenedores y VPC segura.",
    fullDescription: "Diseño e implementación de una arquitectura de nube completa para una startup fintech. Se priorizó el aislamiento de redes y la encriptación en tránsito y en reposo para cumplir con normativas PCI-DSS.",
    challenges: "Automatizar la rotación de secretos sin tiempo de inactividad y gestionar el estado de Terraform en un equipo distribuido.",
    results: "Despliegues reducidos de 2 horas a 15 minutos y 99.99% de uptime garantizado por SLA.",
    image: "https://images.unsplash.com/photo-1451187580459-43490279c0fa?auto=format&fit=crop&w=800&q=80"
  },
  {
    id: 3,
    title: "Pentesting Toolkit",
    category: "Seguridad",
    tech: ["Python", "Bash", "Kali"],
    description: "Suite de scripts automatizados para análisis de vulnerabilidades en redes corporativas.",
    fullDescription: "Conjunto de herramientas CLI desarrolladas en Python para automatizar las fases de reconocimiento y escaneo en pruebas de penetración. Incluye módulos para enumeración de subdominios, detección de puertos abiertos y fingerprinting de servicios.",
    challenges: "Evitar falsos positivos y optimizar la velocidad de escaneo sin alertar a los sistemas IDS/IPS básicos.",
    results: "Utilizado en 5 auditorías de seguridad exitosas, identificando vulnerabilidades críticas antes de la explotación.",
    image: "https://images.unsplash.com/photo-1555949963-ff9fe0c870eb?auto=format&fit=crop&w=800&q=80"
  },
  {
    id: 4,
    title: "Legacy PHP Migration",
    category: "PHP",
    tech: ["PHP 8", "Laravel", "MySQL"],
    description: "Refactorización y migración de sistema legado a arquitectura moderna MVC.",
    fullDescription: "Migración estratégica de un monolito PHP 5.6 a Laravel 10. Se utilizó el patrón Strangler Fig para reemplazar gradualmente funcionalidades sin detener el servicio.",
    challenges: "Mantener la integridad de los datos durante la migración de una base de datos desnormalizada a un esquema relacional estricto.",
    results: "Deuda técnica eliminada y mejora del 300% en el tiempo de respuesta del servidor.",
    image: "https://images.unsplash.com/photo-1599507593499-a3f7d7d97663?auto=format&fit=crop&w=800&q=80"
  },
  {
    id: 5,
    title: "Firewall Log Analyzer",
    category: "Seguridad",
    tech: ["Python", "ELK Stack"],
    description: "Sistema de detección de intrusiones basado en análisis de logs en tiempo real.",
    fullDescription: "Solución SIEM ligera construida sobre Elastic Stack. Ingesta logs de firewalls Cisco y servidores Linux para detectar patrones de ataque de fuerza bruta y escaneos laterales.",
    challenges: "Procesar grandes volúmenes de logs (GBs por hora) con latencia mínima para generar alertas en tiempo real.",
    results: "Implementado en 3 clientes corporativos, detectando intentos de intrusión en tiempo real.",
    image: "https://images.unsplash.com/photo-1563206767-5b1d97299337?auto=format&fit=crop&w=800&q=80"
  },
  {
    id: 6,
    title: "API Gateway Corporativo",
    category: "Infraestructura",
    tech: ["Nginx", "Lua", "Redis"],
    description: "Gateway de alto rendimiento con rate limiting y autenticación centralizada.",
    fullDescription: "Capa de entrada unificada para una arquitectura de microservicios. Gestiona autenticación JWT, limitación de tasa (Rate Limiting) y balanceo de carga inteligente.",
    challenges: "Optimizar el rendimiento de Lua en Nginx para añadir menos de 5ms de latencia por petición.",
    results: "Capacidad para manejar 10k req/s con autenticación completa.",
    image: "https://images.unsplash.com/photo-1558494949-ef526b0042a0?auto=format&fit=crop&w=800&q=80"
  }
];

const timelineData = [
  {
    id: 101,
    year: "2024",
    title: "Certificación CISSP",
    subtitle: "ISC2",
    description: "Especialización avanzada en seguridad de la información y arquitectura de defensa.",
    details: "Obtención de la certificación líder en ciberseguridad. El estudio abarcó los 8 dominios del CBK, incluyendo gestión de riesgos, seguridad de activos y operaciones de seguridad. Proyecto final enfocado en diseño de seguridad para entornos híbridos."
  },
  {
    id: 102,
    year: "2023",
    title: "Senior Full Stack Developer",
    subtitle: "TechSolutions Inc.",
    description: "Liderazgo técnico de equipos web y migración a arquitecturas cloud-native.",
    details: "Responsable de un equipo de 5 desarrolladores. Lideré la transición de una arquitectura monolítica on-premise a microservicios en AWS. Implementé estándares de código, revisión de pares y pipelines automatizados de CI/CD."
  },
  {
    id: 103,
    year: "2021",
    title: "AWS Solutions Architect Associate",
    subtitle: "Amazon Web Services",
    description: "Validación de conocimientos en diseño de sistemas distribuidos costo-eficientes y tolerantes a fallos.",
    details: "Certificación enfocada en el diseño de soluciones escalables. Profundización en servicios como EC2, RDS, S3, Lambda y VPC. Implementación de prácticas de Well-Architected Framework."
  },
  {
    id: 104,
    year: "2019",
    title: "Ingeniería en Sistemas",
    subtitle: "Universidad Tecnológica",
    description: "Graduado con honores. Tesis enfocada en criptografía aplicada.",
    details: "Formación académica rigurosa en algoritmos, estructuras de datos y arquitectura de computadores. Tesis: 'Implementación de curva elíptica para sistemas de mensajería segura en dispositivos IoT'."
  }
];

// --- ESTILOS CSS (NATIVO) ---

const cssStyles = `
  :root {
    --primary: #2563EB;
    --primary-dark: #1d4ed8;
    --secondary: #0f172a;
    --text-main: #334155;
    --text-light: #64748b;
    --bg-body: #f8fafc;
    --bg-white: #ffffff;
    --card-shadow: 0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05);
    --card-hover: 0 20px 25px -5px rgba(0, 0, 0, 0.1), 0 10px 10px -5px rgba(0, 0, 0, 0.04);
    --transition: all 0.3s ease;
  }

  * { margin: 0; padding: 0; box-sizing: border-box; }

  body {
    font-family: 'Montserrat', -apple-system, sans-serif;
    background-color: var(--bg-body);
    color: var(--text-main);
    line-height: 1.6;
  }

  h1, h2, h3, h4 {
    font-family: 'Lato', sans-serif;
    font-weight: 700;
    color: var(--secondary);
    margin-bottom: 1rem;
  }

  a { text-decoration: none; color: inherit; cursor: pointer;}
  button { font-family: inherit; cursor: pointer; border: none; outline: none; }

  .container { max-width: 1200px; margin: 0 auto; padding: 0 20px; }
  .section { padding: 80px 0; }

  /* Navigation */
  .navbar {
    position: fixed; top: 0; left: 0; width: 100%;
    background: rgba(255, 255, 255, 0.95); backdrop-filter: blur(10px);
    z-index: 1000; box-shadow: 0 2px 10px rgba(0,0,0,0.05); height: 70px;
    display: flex; align-items: center;
  }
  .navbar-content { display: flex; justify-content: space-between; align-items: center; width: 100%; }
  .logo { font-size: 1.5rem; font-weight: 800; color: var(--primary); }
  .nav-links { display: flex; gap: 30px; }
  .nav-links a { font-weight: 500; color: var(--text-main); transition: var(--transition); }
  .nav-links a:hover { color: var(--primary); }

  /* Hero */
  .hero { min-height: 100vh; padding-top: 80px; display: flex; align-items: center; background: linear-gradient(135deg, #f8fafc 0%, #eef2ff 100%); }
  .hero-content { display: grid; grid-template-columns: 1fr 1fr; gap: 50px; align-items: center; }
  .hero-text h1 { font-size: 3.5rem; line-height: 1.1; margin-bottom: 20px; }
  .hero-text:nth-child(1) {font-size: 1.11rem;}
  .highlight { color: var(--primary); }
  .hero-image-container { height: 500px; border-radius: 20px; overflow: hidden; box-shadow: 0 20px 40px rgba(0,0,0,0.1); }
  .hero-image { width: 100%; height: 100%; object-fit: cover; }

  /* Components */
  .btn { display: inline-block; padding: 12px 30px; margin-top: 1rem; border-radius: 50px; font-weight: 600; transition: var(--transition); font-size: rem; }
  .btn-primary { background-color: var(--primary); color: white; box-shadow: 0 4px 15px rgba(37, 99, 235, 0.3); }
  .btn-primary:hover { background-color: var(--primary-dark); transform: translateY(-2px); }
  .btn-outline { border: 2px solid var(--primary); color: var(--primary); margin-left: 15px; background: transparent;}
  .btn-outline:hover { background-color: var(--primary); color: white; }
  .btn-text { background: none; color: var(--primary); font-weight: 600; display: flex; align-items: center; gap: 5px; padding: 0; margin-top: 15px; font-size: 0.95rem; }
  .btn-text:hover { gap: 8px; text-decoration: underline; }

  .section-title { font-size: 2.5rem; text-align: center; margin-bottom: 1rem; }
  .section-subtitle { text-align: center; color: var(--primary); font-weight: 700; text-transform: uppercase; letter-spacing: 2px; font-size: 0.9rem; margin-bottom: 10px; }

  /* Cards */
  .skills-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 30px; margin-top: 50px; }
  .skill-card { background: var(--bg-white); padding: 40px 30px; border-radius: 15px; box-shadow: var(--card-shadow); transition: var(--transition); border-top: 4px solid transparent; display: flex; flex-direction: column; align-items: flex-start; cursor: default; }
  .skill-card:hover { transform: translateY(-10px); box-shadow: var(--card-hover); border-top-color: var(--primary); }
  .icon-box { width: 60px; height: 60px; background-color: #eff6ff; border-radius: 12px; display: flex; align-items: center; justify-content: center; margin-bottom: 20px; color: var(--primary); }
  .tag { background-color: #f1f5f9; padding: 5px 10px; border-radius: 5px; font-size: 0.85rem; color: var(--text-main); font-weight: 500; display: inline-block; margin-right: 5px; margin-bottom: 5px;}

  /* Projects */
  .projects-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 30px; margin-top: 40px; }
  .project-card { background: var(--bg-white); border-radius: 15px; overflow: hidden; box-shadow: var(--card-shadow); transition: var(--transition); display: flex; flex-direction: column; }
  .project-img-wrap { height: 200px; overflow: hidden; }
  .project-img { width: 100%; height: 100%; object-fit: cover; transition: transform 0.5s ease; }
  .project-info { padding: 25px; flex-grow: 1; display: flex; flex-direction: column; }
  .project-category { font-size: 0.8rem; text-transform: uppercase; color: var(--primary); font-weight: 700; margin-bottom: 10px; display: block; }
  
  .filter-container { display: flex; justify-content: center; flex-wrap: wrap; gap: 15px; margin-bottom: 40px; }
  .filter-btn { background: transparent; border: 1px solid #e2e8f0; padding: 8px 20px; border-radius: 25px; color: var(--text-light); font-weight: 600; transition: var(--transition); }
  .filter-btn.active, .filter-btn:hover { background-color: var(--primary); color: white; border-color: var(--primary); }

  /* Timeline */
  .timeline-container { position: relative; max-width: 800px; margin: 0 auto; }
  .timeline-container::before { content: ''; position: absolute; left: 50%; top: 0; bottom: 0; width: 2px; background: #e2e8f0; transform: translateX(-50%); }
  .timeline-item { margin-bottom: 50px; position: relative; width: 100%; display: flex; justify-content: center; align-items: center; }
  .timeline-dot { position: absolute; left: 50%; width: 20px; height: 20px; background: var(--primary); border: 4px solid #fff; border-radius: 50%; transform: translateX(-50%); z-index: 2; box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.2); }
  .timeline-content { width: 45%; background: var(--bg-white); padding: 25px; border-radius: 12px; box-shadow: var(--card-shadow); position: relative; }
  .timeline-item:nth-child(odd) { justify-content: flex-start; flex-direction: row-reverse; }
  .timeline-item:nth-child(even) { justify-content: flex-end; }
  .timeline-item:nth-child(odd) .timeline-content { margin-right: 50px; text-align: right; }
  .timeline-item:nth-child(odd) .timeline-content .btn-text { justify-content: flex-end; }
  .timeline-item:nth-child(even) .timeline-content { margin-left: 50px; text-align: left; }
  .timeline-year { display: inline-block; background: #eff6ff; color: var(--primary); padding: 4px 12px; border-radius: 20px; font-size: 0.85rem; font-weight: 700; margin-bottom: 10px; }

  /* Contact */
  .contact-container { display: grid; grid-template-columns: 1fr 1fr; gap: 50px; background: var(--bg-white); padding: 50px; border-radius: 20px; box-shadow: var(--card-shadow); }
  .info-item { display: flex; align-items: center; gap: 15px; margin-bottom: 20px; color: var(--text-light); }
  .social-links { display: flex; gap: 20px; margin-top: 30px; }
  .social-btn { width: 45px; height: 45px; border-radius: 50%; background-color: #f1f5f9; display: flex; align-items: center; justify-content: center; color: var(--text-main); transition: var(--transition); }
  .social-btn:hover { background-color: var(--primary); color: white; transform: translateY(-3px); }
  .form-control { width: 100%; padding: 12px 15px; border: 1px solid #e2e8f0; border-radius: 8px; margin-bottom: 20px; font-family: inherit; }
  
  /* DETAIL VIEW STYLES (Las "Nuevas Pestañas") */
  .detail-view {
    position: fixed;
    top: 0; left: 0; width: 100%; height: 100%;
    background: var(--bg-body);
    z-index: 2000;
    overflow-y: auto;
    animation: slideIn 0.4s cubic-bezier(0.16, 1, 0.3, 1);
  }

  @keyframes slideIn {
    from { transform: translateY(100%); opacity: 0; }
    to { transform: translateY(0); opacity: 1; }
  }

  .detail-header {
    background: white;
    padding: 20px 0;
    box-shadow: 0 2px 10px rgba(0,0,0,0.05);
    position: sticky;
    top: 0;
    z-index: 10;
  }

  .back-btn {
    display: flex; align-items: center; gap: 8px;
    font-weight: 600; color: var(--text-light);
    background: none; border: none; cursor: pointer;
    font-size: 1rem; transition: var(--transition);
  }
  .back-btn:hover { color: var(--primary); transform: translateX(-5px); }

  .detail-content-container {
    max-width: 900px; margin: 40px auto; padding: 0 20px 60px;
  }

  .detail-hero {
    background: white;
    border-radius: 20px;
    padding: 40px;
    margin-bottom: 30px;
    box-shadow: var(--card-shadow);
  }

  .detail-grid {
    display: grid; grid-template-columns: 2fr 1fr; gap: 40px;
  }

  .detail-section {
    background: white; border-radius: 15px; padding: 30px;
    margin-bottom: 30px; box-shadow: var(--card-shadow);
  }

  .detail-list li {
    margin-bottom: 12px; display: flex; align-items: flex-start; gap: 10px;
  }

  /* Responsive */
  @media (max-width: 768px) {
    .hero-content, .contact-container, .detail-grid { grid-template-columns: 1fr; }
    .hero-text h1 { font-size: 2.5rem; }
    .timeline-item, .timeline-item:nth-child(odd), .timeline-item:nth-child(even) { flex-direction: row; justify-content: flex-start; }
    .timeline-container::before { left: 20px; }
    .timeline-dot { left: 20px; }
    .timeline-content, .timeline-item:nth-child(odd) .timeline-content, .timeline-item:nth-child(even) .timeline-content { width: calc(100% - 60px); margin-left: 60px; margin-right: 0; text-align: left; }
    .timeline-item:nth-child(odd) .timeline-content .btn-text { justify-content: flex-start; }
  }
`;

// --- COMPONENTES DE VISTA DE DETALLE ---

const DetailView = ({ onClose, title, category, description, children }) => (
  <div className="detail-view">
    <div className="detail-header">
      <div className="container">
        <button onClick={onClose} className="back-btn">
          <ArrowLeft size={20} /> Volver al Portafolio
        </button>
      </div>
    </div>
    
    <div className="detail-content-container">
      <div className="detail-hero">
        <span className="section-subtitle">{category}</span>
        <h1 style={{fontSize: '2.5rem', marginTop: '10px', marginBottom: '20px'}}>{title}</h1>
        <p style={{fontSize: '1.1rem', color: 'var(--text-light)'}}>{description}</p>
      </div>
      {children}
    </div>
  </div>
);

const SkillDetail = ({ id, onClose }) => {
  const data = skillsDetails[id];
  return (
    <DetailView onClose={onClose} title={data.title} category="Habilidad Principal" description={data.description}>
      <div className="detail-grid">
        <div className="detail-section">
          <h3>Módulos & Conocimientos</h3>
          <ul className="detail-list" style={{listStyle: 'none'}}>
            {data.modules.map((mod, i) => (
              <li key={i}><CheckCircle size={18} color="var(--primary)" style={{minWidth: '18px', marginTop: '3px'}}/> {mod}</li>
            ))}
          </ul>
        </div>
        <div className="detail-section" style={{height: 'fit-content'}}>
          <h3>Herramientas</h3>
          <div className="skill-tags">
            {data.tools.map((t, i) => (
              <span key={i} className="tag" style={{fontSize: '0.9rem', padding: '8px 12px'}}>{t}</span>
            ))}
          </div>
        </div>
      </div>
    </DetailView>
  );
};

const ProjectDetail = ({ id, onClose }) => {
  const project = projectsData.find(p => p.id === id);
  return (
    <DetailView onClose={onClose} title={project.title} category={project.category} description={project.fullDescription}>
      <img 
        src={project.image} 
        alt={project.title} 
        style={{width: '100%', height: '400px', objectFit: 'cover', borderRadius: '15px', marginBottom: '30px'}} 
      />
      
      <div className="detail-grid">
        <div>
          <div className="detail-section">
            <h3>El Desafío</h3>
            <p className="about-text" style={{fontSize: '1rem'}}>{project.challenges}</p>
          </div>
          <div className="detail-section">
            <h3>Resultados</h3>
            <p className="about-text" style={{fontSize: '1rem'}}>{project.results}</p>
          </div>
        </div>
        
        <div>
          <div className="detail-section">
            <h3>Stack Tecnológico</h3>
            <div className="skill-tags">
              {project.tech.map((t, i) => (
                <span key={i} className="tag" style={{fontSize: '0.9rem', padding: '8px 12px'}}>{t}</span>
              ))}
            </div>
          </div>
          <button className="btn btn-primary" style={{width: '100%'}}>Ver Código <ExternalLink size={16} style={{marginLeft: '5px'}}/></button>
        </div>
      </div>
    </DetailView>
  );
};

const ExperienceDetail = ({ id, onClose }) => {
  const exp = timelineData.find(t => t.id === id);
  return (
    <DetailView onClose={onClose} title={exp.title} category={exp.year} description={exp.description}>
      <div className="detail-section">
        <h3>Detalles de la Experiencia</h3>
        <p style={{fontSize: '1.1rem', color: 'var(--text-main)', marginBottom: '20px'}}>{exp.details}</p>
        
        <div style={{padding: '20px', background: '#eff6ff', borderRadius: '10px', marginTop: '20px'}}>
          <h4 style={{marginBottom: '10px', color: 'var(--primary)'}}>Logros Clave</h4>
          <ul style={{listStyle: 'none', paddingLeft: '0'}}>
            <li style={{marginBottom: '10px', display: 'flex', gap: '10px'}}>
              <CheckCircle size={18} color="var(--primary)"/> Liderazgo de equipos y gestión de stakeholders.
            </li>
            <li style={{marginBottom: '10px', display: 'flex', gap: '10px'}}>
              <CheckCircle size={18} color="var(--primary)"/> Implementación exitosa de tecnologías modernas.
            </li>
          </ul>
        </div>
      </div>
    </DetailView>
  );
};

// --- COMPONENTES PRINCIPALES (HOME) ---

const Navbar = () => (
  <nav className="navbar">
    <div className="container navbar-content">
      <div className="logo">Eben<span style={{color: 'var(--text-main)'}}>Code</span></div>
      <div className="nav-links" style={{ display: window.innerWidth <= 768 ? 'none' : 'flex' }}>
        <a href="#home">Inicio</a>
        <a href="#about">Sobre Mí</a>
        <a href="#skills">Habilidades</a>
        <a href="#projects">Proyectos</a>
        <a href="#timeline">Trayectoria</a>
      </div>
    </div>
  </nav>
);

const Hero = () => (
  <section id="home" className="hero">
    <div className="container hero-content">
      <div className="hero-text">
        <h1>
          Tecnico <span className="highlight">Infraestructura</span>,<br />
          Especializado en Ciberseguridad con <span className="highlight">Python</span> y Desarrollo web
        </h1>
        <p className="hero-subtitle">
          Diseño soluciones digitales robustas integrando código limpio, arquitectura escalable y principios de seguridad defensiva.
        </p>
        <div>
          <a href="#projects" className="btn btn-primary">Ver Proyectos</a>
          <button className="btn btn-outline">Contáctame</button>
        </div>
      </div>
      <div className="hero-image-container">
        <img src="https://images.unsplash.com/photo-1498050108023-c5249f4df085?auto=format&fit=crop&w=1352&q=80" alt="Workspace" className="hero-image"/>
      </div>
    </div>
  </section>
);

const Skills = ({ onNavigate }) => (
  <section id="skills" className="section">
    <div className="container">
      <p className="section-subtitle">Competencias Nucleares</p>
      <h2 className="section-title">Mis Tres Pilares</h2>
      
      <div className="skills-grid">
        <div className="skill-card">
          <div className="icon-box"><Code size={32} /></div>
          <h3>Desarrollo Web</h3>
          <p>Creación de SPAs modernas con foco en la experiencia de usuario y aplicacionjes web avanzadas</p>
          <div className="skill-tags">
            <span className="tag">React</span><span className="tag">Node.js</span> <span className="tag">Laravel</span>
          </div>
          <button onClick={() => onNavigate('skill', 'web')} className="btn-text">
            Explorar en Profundidad <ChevronRight size={16} />
          </button>
        </div>

        <div className="skill-card">
          <div className="icon-box"><Server size={32} /></div>
          <h3>Infraestructura & IT</h3>
          <p>Administración de sistemas, diseño de redes y mantenimiento de servidores</p>
          <div className="skill-tags">
            <span className="tag">SQL</span><span className="tag">Windows & Linux</span>Redes<span className="tag"></span>
          </div>
          <button onClick={() => onNavigate('skill', 'infra')} className="btn-text">
            Explorar en Profundidad <ChevronRight size={16} />
          </button>
        </div>

        <div className="skill-card">
          <div className="icon-box"><Shield size={32} /></div>
          <h3>Ciberseguridad con Python</h3>
          <p>Análisis de vulnerabilidades y pentesting. Uso avanzado de Python para tareas.</p>
          <div className="skill-tags">
            <span className="tag">Python</span><span className="tag">Kali</span><span className="tag">TCP/IP</span>
          </div>
          <button onClick={() => onNavigate('skill', 'sec')} className="btn-text">
            Explorar en Profundidad <ChevronRight size={16} />
          </button>
        </div>
      </div>
    </div>
  </section>
);

const Projects = ({ onNavigate }) => {
  const [filter, setFilter] = useState("Todos");
  const filters = ["Todos", "Web","PHP", "Infraestructura", "Python"];
  const filteredProjects = filter === "Todos" ? projectsData : projectsData.filter(p => p.category === filter);

  return (
    <section id="projects" className="section" style={{ background: 'white' }}>
      <div className="container">
        <p className="section-subtitle">Portafolio</p>
        <h2 className="section-title">Proyectos Destacados</h2>
        <div className="filter-container">
          {filters.map(f => (
            <button key={f} onClick={() => setFilter(f)} className={`filter-btn ${filter === f ? 'active' : ''}`}>{f}</button>
          ))}
        </div>
        <div className="projects-grid">
          {filteredProjects.map(project => (
            <div key={project.id} className="project-card">
              <div className="project-img-wrap">
                <img src={project.image} alt={project.title} className="project-img" />
              </div>
              <div className="project-info">
                <span className="project-category">{project.category}</span>
                <h3>{project.title}</h3>
                <p className="project-desc">{project.description}</p>
                <div style={{marginTop: 'auto'}}>
                  <button onClick={() => onNavigate('project', project.id)} className="btn-text">
                    Leer Caso de Estudio <ChevronRight size={16} />
                  </button>
                </div>
              </div>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
};

const Timeline = ({ onNavigate }) => (
  <section id="timeline" className="section">
    <div className="container">
      <p className="section-subtitle">Experiencia & Educación</p>
      <h2 className="section-title">Mi Trayectoria</h2>
      <div className="timeline-container">
        {timelineData.map((item, index) => (
          <div className="timeline-item" key={index}>
            <div className="timeline-dot"></div>
            <div className="timeline-content">
              <span className="timeline-year">{item.year}</span>
              <h3>{item.title}</h3>
              <h4 style={{fontSize: '1rem', color: 'var(--text-light)', marginBottom: '10px'}}>{item.subtitle}</h4>
              <p style={{fontSize: '0.95rem', marginBottom: '15px'}}>{item.description}</p>
              <button onClick={() => onNavigate('experience', item.id)} className="btn-text">
                Ver Detalles <ChevronRight size={16} />
              </button>
            </div>
          </div>
        ))}
      </div>
    </div>
  </section>
);

const Contact = () => (
  <section id="contact" className="section" style={{paddingBottom: '100px'}}>
    <div className="container">
      <h2 className="section-title">Hablemos</h2>
      <div className="contact-container">
        <div className="contact-info">
          <h3>¿Iniciamos un proyecto?</h3>
          <p style={{color: 'var(--text-light)'}}>Disponible para consultorías y desarrollo.</p>
          <div className="social-links">
            <a className="social-btn"><Github size={20} /></a>
            <a className="social-btn"><Linkedin size={20} /></a>
          </div>
        </div>
        <form className="contact-form" onSubmit={(e) => e.preventDefault()}>
          <input type="text" className="form-control" placeholder="Tu Nombre" />
          <input type="email" className="form-control" placeholder="Tu Email" />
          <textarea className="form-control" placeholder="Mensaje..." style={{resize: 'vertical', minHeight: '100px'}}></textarea>
          <button className="btn btn-primary" style={{width: '100%'}}>Enviar</button>
        </form>
      </div>
    </div>
  </section>
);

const Footer = () => (
  <footer style={{background: 'var(--secondary)', color: 'white', padding: '40px 0', textAlign: 'center'}}>
    <div className="container"><p style={{opacity: 0.7}}>© 2024 Alex Dev.</p></div>
  </footer>
);

// --- COMPONENTE APP PRINCIPAL ---

const App = () => {
  // Estado para manejar la navegación " SPA dentro de SPA"
  const [viewState, setViewState] = useState({ type: 'home', id: null });

  const navigate = (type, id = null) => {
    window.scrollTo(0, 0);
    setViewState({ type, id });
  };

  const goHome = () => setViewState({ type: 'home', id: null });

  return (
    <>
      <style>{cssStyles}</style>
      <link href="https://fonts.googleapis.com/css2?family=Lato:wght@400;700;900&family=Montserrat:wght@300;400;500;600;700&display=swap" rel="stylesheet" />

      <div className="app">
        {viewState.type === 'home' && (
          <>
            <Navbar />
            <Hero />
            <section id="about" className="section" style={{ background: 'white' }}>
              <div className="container">
                <div className="about-content">
                  <p className="section-subtitle">Sobre Mi</p>
                  <h2 className="section-title">Ezequiel Villalba</h2>
                  <p className="about-text">
                    Soy de Montevideo y tengo 23 años. Estudié el bachillerato de informática plan <strong> Desarrollo y Soporte</strong> donde aprendí todo lo relacionado con la informática. 
                    También estudié un auxiliar en Cisco de un año de Redes & IT donde conseguí el <strong>CCNA1 v7</strong> y actualmente estudio la <strong>tecnicatura en Redes & Software</strong>, además, he realizado cursos en Udemy y Coderhouse orientado a Desarrollo web .
                    La informática me ha gustado desde chico. A partir de los 12 años asistía a talleres de robótica, a los 15 fui parte de Sumo Robótica y a los 16 participé de la construcción y programación de un bastón para ciegos utilizando Arduino.
                    También estudié <strong>Inglés</strong>, por tiempos no realicé el examen First, pero tengo el Pet y pero mi nivel es mayor a First (medio-avanzado). Además, siempre me fascinó la lectura y los idiomas: estoy cursando muy lentamente la carrera en Filsofía y filología, por lo que me gusta mucho investigar y socializar.
                    Entiendo que <strong>lo más esencial en una empresa de IT es: </strong> una comunicación abierta y una actitud de siempre querer aprender y saber que no se sabe todo de todo.
                  </p>
                </div>
              </div>
            </section>
            <Skills onNavigate={navigate} />
            <Projects onNavigate={navigate} />
            <Timeline onNavigate={navigate} />
            <Contact />
            <Footer />
          </>
        )}

        {viewState.type === 'skill' && (
          <SkillDetail id={viewState.id} onClose={goHome} />
        )}

        {viewState.type === 'project' && (
          <ProjectDetail id={viewState.id} onClose={goHome} />
        )}

        {viewState.type === 'experience' && (
          <ExperienceDetail id={viewState.id} onClose={goHome} />
        )}
      </div>
    </>
  );
};

export default App;