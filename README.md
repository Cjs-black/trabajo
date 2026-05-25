# SecureVault — Guía de instalación completa

## Estructura del proyecto

```
securevault/
├── frontend/
│   └── index.html          ← La plataforma (abre en cualquier navegador)
├── backend/
│   ├── api/auth.js         ← API serverless para Vercel
│   ├── package.json
│   └── .env.example        ← Variables de entorno
└── supabase_schema.sql     ← Base de datos
```

---

## PASO 1 — Crear la base de datos en Supabase (5 min, GRATIS)

1. Ve a https://supabase.com → "Start your project" → crea cuenta
2. "New Project" → ponle nombre (ej: securevault) → elige región **South America**
3. Guarda la contraseña del proyecto
4. Espera que inicie (~2 min)
5. Ve a **SQL Editor** → **New Query**
6. Copia y pega todo el contenido de `supabase_schema.sql`
7. Clic en **Run** → debe decir "Success"

### Obtener tus credenciales de Supabase:
- Ve a **Settings → API**
- Copia la **URL del proyecto** → `https://XXXX.supabase.co`
- Copia la **service_role key** (la segunda, más larga) → NO uses la anon key

---

## PASO 2 — Desplegar el backend en Vercel (5 min, GRATIS)

1. Ve a https://vercel.com → crea cuenta con GitHub
2. "Add New Project" → "Import Git Repository"
   - O usa la carpeta `backend/` subiendo los archivos manualmente
3. En **Environment Variables** agrega:

| Variable              | Valor                                  |
|-----------------------|----------------------------------------|
| SUPABASE_URL          | https://XXXX.supabase.co               |
| SUPABASE_SERVICE_KEY  | tu service_role key de Supabase        |
| TWILIO_SID            | ACxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx     |
| TWILIO_TOKEN          | tu auth token de Twilio                |
| TWILIO_FROM           | +1XXXXXXXXXX (tu número Twilio)        |

4. Clic en **Deploy**
5. Copia la URL del proyecto: `https://tu-proyecto.vercel.app`

---

## PASO 3 — Configurar EmailJS (3 min, GRATIS)

1. Ve a https://emailjs.com → crea cuenta
2. **Add New Service** → Gmail → autoriza tu cuenta Google
3. Copia el **Service ID**
4. **Email Templates → Create Template**
   - Subject: `Tu código de acceso SecureVault`
   - Body:
     ```
     Hola {{nombre}},

     Tu código de verificación es:

     {{code}}

     Válido por 10 minutos. No lo compartas con nadie.
     ```
5. Copia el **Template ID**
6. **Account** → copia tu **Public Key**

---

## PASO 4 — Configurar el frontend

Abre `frontend/index.html` y edita el bloque CONFIG:

```javascript
const CONFIG = {
  apiUrl: 'https://tu-proyecto.vercel.app/api/auth',  // URL de Vercel
  emailjs: {
    publicKey:  'tu_public_key',
    serviceId:  'tu_service_id',
    templateId: 'tu_template_id',
  }
};
```

---

## PASO 5 — Agregar usuarios a la base de datos

En Supabase → **Table Editor → usuarios** → **Insert Row**, o vía SQL:

```sql
INSERT INTO usuarios (nombre, email, password, telefono) VALUES
  ('Tu Nombre', 'tu@correo.com', 'tupassword', '+51987654321');
```

**Números válidos:** Solo peruanos con formato `+51 9XXXXXXXX`

---

## Twilio — Nota importante sobre números peruanos

Con la cuenta **Trial gratuita** de Twilio:
- Solo puedes enviar SMS a números **verificados** en tu cuenta
- Para enviar a cualquier número peruano necesitas comprar crédito (~$20)
- Ve a Twilio → **Verified Caller IDs** para agregar números de prueba

---

## Flujo de autenticación

```
[Login con email + contraseña]
         ↓ (validado contra Supabase)
[Elegir método: SMS o Email]
         ↓
[Backend genera código OTP de 6 dígitos]
[Guarda en tabla otp_codes con expiración 10 min]
         ↓
[SMS vía Twilio] o [Email vía EmailJS]
         ↓
[Usuario ingresa código]
[Backend verifica contra Supabase]
[Marca OTP como usado]
         ↓
[Acceso concedido ✓]
```
