using System;
using System.Data.Entity.Infrastructure;
using System.Diagnostics;
using System.Threading.Tasks;
using System.Web;
using System.Web.Mvc;
using Microsoft.AspNet.Identity;
using Microsoft.AspNet.Identity.Owin;
using Microsoft.Owin.Security;
using EcomixIA.Models;
using EcomixIA.Services;

namespace EcomixIA.Controllers
{
    [Authorize]
    public class AccountController : Controller
    {
        private ApplicationUserManager _userManager;
        private ApplicationSignInManager _signInManager;
        private ApplicationRoleManager _roleManager;
        private ApplicationDbContext _dbContext;
        private readonly IEmailDomainValidator _domainValidator;
        private readonly IRegistrationSafetyGate _safetyGate;
        private readonly IRequestRateLimiter _rateLimiter;
        private readonly IAuditService _auditService;

        public AccountController()
            : this(null, null, null, null, new EmailDomainValidator(), new RegistrationSafetyGate(), new RequestRateLimiter(), new AuditService())
        {
        }

        public AccountController(
            ApplicationUserManager userManager,
            ApplicationSignInManager signInManager,
            ApplicationRoleManager roleManager,
            ApplicationDbContext dbContext,
            IEmailDomainValidator domainValidator,
            IRegistrationSafetyGate safetyGate,
            IRequestRateLimiter rateLimiter = null,
            IAuditService auditService = null)
        {
            _userManager = userManager;
            _signInManager = signInManager;
            _roleManager = roleManager;
            _dbContext = dbContext;
            _domainValidator = domainValidator ?? new EmailDomainValidator();
            _safetyGate = safetyGate ?? new RegistrationSafetyGate();
            _rateLimiter = rateLimiter ?? new RequestRateLimiter();
            _auditService = auditService ?? new AuditService();
        }

        public ApplicationUserManager UserManager
        {
            get => _userManager ?? HttpContext?.GetOwinContext()?.GetUserManager<ApplicationUserManager>();
            private set => _userManager = value;
        }

        public ApplicationSignInManager SignInManager
        {
            get => _signInManager ?? HttpContext?.GetOwinContext()?.Get<ApplicationSignInManager>();
            private set => _signInManager = value;
        }

        public ApplicationRoleManager RoleManager
        {
            get => _roleManager ?? HttpContext?.GetOwinContext()?.Get<ApplicationRoleManager>();
            private set => _roleManager = value;
        }

        public ApplicationDbContext DbContext
        {
            get => _dbContext ?? HttpContext?.GetOwinContext()?.Get<ApplicationDbContext>();
            private set => _dbContext = value;
        }

        private IAuthenticationManager _authManager;
        public IAuthenticationManager AuthenticationManager
        {
            get => _authManager ?? HttpContext?.GetOwinContext()?.Authentication;
            set => _authManager = value;
        }

        private string ClientIp
        {
            get
            {
                try
                {
                    if (System.Web.HttpContext.Current != null && System.Web.HttpContext.Current.Request != null)
                    {
                        return System.Web.HttpContext.Current.Request.UserHostAddress ?? "127.0.0.1";
                    }
                    return "127.0.0.1";
                }
                catch { return "127.0.0.1"; }
            }
        }

        private string RequestScheme
        {
            get
            {
                try
                {
                    if (System.Web.HttpContext.Current != null && System.Web.HttpContext.Current.Request != null && System.Web.HttpContext.Current.Request.Url != null)
                    {
                        return System.Web.HttpContext.Current.Request.Url.Scheme;
                    }
                    return "https";
                }
                catch { return "https"; }
            }
        }

        private bool IsAccountEmailAllowed(string email)
        {
            return _domainValidator.IsDomainAllowed(email)
                && TransactionalEmailSenderFactory.IsPilotRecipientAllowed(email);
        }

        private bool CanConfirmEmail()
        {
            var context = DbContext;
            return _safetyGate.IsRegistrationAllowed(context, out _)
                || _safetyGate.IsPublicRecoveryAllowed(context, out _);
        }

        private string AccountLink(string action, string code, string userId = null)
        {
            string path = Url?.Action(action, "Account") ?? $"/Account/{action}";
            var origin = RegistrationSafetyGate.CanonicalAccountOrigin();
            string link = origin == null
                ? Url?.Action(action, "Account", routeValues: null, protocol: RequestScheme) ?? path
                : origin.GetLeftPart(UriPartial.Authority) + path;
            string fragment = $"#code={Uri.EscapeDataString(code)}";
            if (userId != null)
            {
                fragment += $"&userId={Uri.EscapeDataString(userId)}";
            }
            return HttpUtility.HtmlAttributeEncode(link + fragment);
        }

        private void ProtectTokenPage()
        {
            ViewBag.SensitiveAccountPage = true;
            var response = HttpContext?.Response;
            if (response != null)
            {
                response.Cache.SetNoStore();
                response.Headers["Referrer-Policy"] = "no-referrer";
                response.Headers["Content-Security-Policy"] = "script-src 'self'; form-action 'self'; base-uri 'none'";
            }
        }

        private void ConfigureLoginView(string returnUrl)
        {
            ViewBag.ReturnUrl = returnUrl;
            ViewBag.AllowPublicRegistration = _safetyGate.IsRegistrationAllowed(DbContext, out _);
            ViewBag.AllowPublicRecovery = _safetyGate.IsPublicRecoveryAllowed(DbContext, out _);
        }

        //
        // GET: /Account/Login
        [AllowAnonymous]
        public ActionResult Login(string returnUrl, string disabled = null)
        {
            if (disabled == "1")
            {
                ViewBag.ErrorMessage = "Su cuenta ha sido inhabilitada por un administrador del sistema. La sesión activa ha sido revocada.";
            }
            ConfigureLoginView(returnUrl);
            return View();
        }

        //
        // POST: /Account/Login
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> Login(LoginViewModel model, string returnUrl)
        {
            ConfigureLoginView(returnUrl);
            if (!ModelState.IsValid)
            {
                return View(model);
            }

            string clientIp = ClientIp;
            string normalizedEmail = _domainValidator.NormalizeEmail(model.Email);

            // 1. Buscar cuenta por correo
            var user = await UserManager.FindByEmailAsync(normalizedEmail);
            if (user == null)
            {
                // Mitigación de enumeración de usuarios (RF-07 / OWASP): Mensaje idéntico ante credenciales incorrectas
                await _auditService.LogEventAsync("Seguridad", "LoginFallido", false, null, normalizedEmail, "Intento de inicio de sesión para cuenta no existente.", clientIp);
                ModelState.AddModelError(string.Empty, "Credenciales incorrectas.");
                return View(model);
            }

            // 2. Verificación de contraseña PRIMERO (Blindaje contra enumeración de cuentas no confirmadas o deshabilitadas)
            bool isPasswordCorrect = await UserManager.CheckPasswordAsync(user, model.Password);
            if (!isPasswordCorrect)
            {
                await UserManager.AccessFailedAsync(user.Id);
                if (await UserManager.IsLockedOutAsync(user.Id))
                {
                    await _auditService.LogEventAsync("Seguridad", "CuentaBloqueada", false, user.Id, user.Email, "Cuenta bloqueada por exceso de intentos fallidos.", clientIp);
                    return View("Lockout");
                }

                await _auditService.LogEventAsync("Seguridad", "LoginFallido", false, user.Id, user.Email, "Contraseña incorrecta.", clientIp);
                ModelState.AddModelError(string.Empty, "Credenciales incorrectas.");
                return View(model);
            }

            // 3. Verificación de estado de cuenta habilitada (IsEnabled - RF-22)
            if (!user.IsEnabled)
            {
                await _auditService.LogEventAsync("Seguridad", "LoginRechazadoDeshabilitado", false, user.Id, user.Email, "Acceso denegado: Cuenta administrativamente deshabilitada.", clientIp);
                ModelState.AddModelError(string.Empty, "Su cuenta se encuentra inhabilitada. Por favor comuníquese con el administrador del sistema.");
                return View(model);
            }

            // 4. Comprobación obligatoria de correo confirmado (RF-06)
            if (!user.EmailConfirmed)
            {
                await _auditService.LogEventAsync("Seguridad", "LoginRechazadoNoConfirmado", false, user.Id, user.Email, "Acceso denegado: Correo no confirmado.", clientIp);
                ModelState.AddModelError(string.Empty, "Debe confirmar su correo electrónico antes de ingresar. Por favor revise el mensaje de activación en su bandeja.");
                return View(model);
            }

            // 5. Credenciales válidas y cuenta activa: reiniciar conteo de fallos y firmar sesión
            await UserManager.ResetAccessFailedCountAsync(user.Id);
            await SignInManager.SignInAsync(user, model.RememberMe, rememberBrowser: false);

            await _auditService.LogEventAsync("Seguridad", "LoginExitoso", true, user.Id, user.Email, "Inicio de sesión exitoso.", clientIp);
            return RedirectToLocal(returnUrl);
        }

        //
        // POST: /Account/LogOff
        [HttpPost]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> LogOff()
        {
            string userId = User?.Identity?.GetUserId();
            string userEmail = User?.Identity?.Name;
            string clientIp = ClientIp;

            AuthenticationManager?.SignOut(DefaultAuthenticationTypes.ApplicationCookie);

            if (!string.IsNullOrEmpty(userId))
            {
                await _auditService.LogEventAsync("Seguridad", "LogOff", true, userId, userEmail, "Cierre de sesión de usuario.", clientIp);
            }

            return RedirectToAction("Index", "Home");
        }

        private ActionResult RedirectToLocal(string returnUrl)
        {
            if (Url != null && Url.IsLocalUrl(returnUrl))
            {
                return Redirect(returnUrl);
            }
            return RedirectToAction("Index", "Home");
        }

        //
        // GET: /Account/Register
        [AllowAnonymous]
        public ActionResult Register()
        {
            // Verificación obligatoria de Safety Gate (Etapa 2)
            if (!_safetyGate.IsRegistrationAllowed(DbContext, out string denialReason))
            {
                ViewBag.DenialReason = denialReason;
                return View("RegistrationDisabled");
            }

            return View(new RegisterViewModel());
        }

        //
        // POST: /Account/Register
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> Register(RegisterViewModel model)
        {
            // 1. Verificación Safety Gate del entorno y base de datos de destino
            if (!_safetyGate.IsRegistrationAllowed(DbContext, out string denialReason))
            {
                ViewBag.DenialReason = denialReason;
                return View("RegistrationDisabled");
            }

            // 2. Validación estricta de dominios de correo (RF-04, RF-05)
            if (string.IsNullOrWhiteSpace(model.Email) || !_domainValidator.IsDomainAllowed(model.Email))
            {
                ModelState.AddModelError("Email", "El dominio de correo no está autorizado. Solamente se admiten cuentas institucionales de la Universidad Privada de Tacna (@upt.pe, @virtual.upt.pe) o cuentas de investigación (@gmail.com).");
            }

            if (!ModelState.IsValid)
            {
                return View(model);
            }

            string clientIp = ClientIp;
            string normalizedEmail = _domainValidator.NormalizeEmail(model.Email);

            if (!TransactionalEmailSenderFactory.IsPilotRecipientAllowed(normalizedEmail))
            {
                return View("RegisterConfirmation");
            }

            if (!_rateLimiter.TryAcquire($"Register_IP_{clientIp}", 5, TimeSpan.FromMinutes(5), out _)
                || !_rateLimiter.TryAcquire($"Register_Account_{normalizedEmail}", 3, TimeSpan.FromMinutes(5), out _))
            {
                ModelState.AddModelError(string.Empty, "Se alcanzó el límite de solicitudes. Intente nuevamente más tarde.");
                return View(model);
            }

            // Los duplicados reciben la misma vista que un alta aceptada.
            var existingUser = await UserManager.FindByEmailAsync(normalizedEmail);
            if (existingUser != null)
            {
                await _auditService.LogEventAsync("Seguridad", "RegistroRechazadoDuplicado", false, existingUser.Id, normalizedEmail, "Intento de registro con correo ya existente.", clientIp);
                return View("RegisterConfirmation");
            }

            // 4. Creación segura de usuario: EmailConfirmed siempre inicia en false (RF-06)
            var user = new ApplicationUser
            {
                UserName = normalizedEmail,
                Email = normalizedEmail,
                EmailConfirmed = false,
                LockoutEnabled = true,
                IsEnabled = true
            };

            var passwordResult = await UserManager.PasswordValidator.ValidateAsync(model.Password);
            if (!passwordResult.Succeeded)
            {
                AddErrors(passwordResult);
                return View(model);
            }

            // El alta y el rol semilla comparten el contexto de Identity y una transacción.
            const string defaultRole = "Registrado";
            try
            {
                if (RoleManager != null && !await RoleManager.RoleExistsAsync(defaultRole))
                {
                    Trace.WriteLine("[AccountController] No se encontró el rol de registro.");
                    return View("RegisterConfirmation");
                }

                using (var transaction = DbContext.Database.BeginTransaction())
                {
                    var createResult = await UserManager.CreateAsync(user, model.Password);
                    if (!createResult.Succeeded)
                    {
                        return View("RegisterConfirmation");
                    }

                    var addRoleResult = await UserManager.AddToRoleAsync(user.Id, defaultRole);
                    if (!addRoleResult.Succeeded)
                    {
                        Trace.WriteLine("[AccountController] No se pudo asignar el rol de registro.");
                        return View("RegisterConfirmation");
                    }

                    transaction.Commit();
                }
            }
            catch (DbUpdateException)
            {
                Trace.WriteLine("[AccountController] El alta no se guardó.");
                return View("RegisterConfirmation");
            }

            try
            {
                string code = await UserManager.GenerateEmailConfirmationTokenAsync(user.Id);
                string callbackUrl = AccountLink("ConfirmEmail", code, user.Id);
                await UserManager.SendEmailAsync(
                    user.Id,
                    "EcoMix IA — Confirme su cuenta de correo",
                    $"<p>Bienvenido a EcoMix IA.</p>" +
                    $"<p>Para activar su cuenta y verificar su correo institucional o de investigación, haga clic en el siguiente enlace:</p>" +
                    $"<p><a href=\"{callbackUrl}\">Confirmar mi cuenta</a></p>" +
                    $"<p>Este enlace es válido por 24 horas.</p>");
            }
            catch (Exception)
            {
                Trace.WriteLine("[AccountController] No se confirmó el envío de activación inicial.");
            }

            await _auditService.LogEventAsync("Seguridad", "RegistroExitoso", true, user.Id, normalizedEmail, "Registro de nueva cuenta de usuario con rol 'Registrado'.", clientIp);
            return View("RegisterConfirmation");
        }

        //
        // GET: /Account/ConfirmEmail
        [HttpGet]
        [AllowAnonymous]
        public ActionResult ConfirmEmail(string userId, string code)
        {
            ProtectTokenPage();
            if (!CanConfirmEmail()
                || string.IsNullOrWhiteSpace(userId) != string.IsNullOrWhiteSpace(code))
            {
                return View("ConfirmEmailError");
            }

            return View(new ConfirmEmailViewModel { UserId = userId, Code = code });
        }

        [HttpPost]
        [ActionName("ConfirmEmail")]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> ConfirmEmailPost(ConfirmEmailViewModel model)
        {
            ProtectTokenPage();
            if (!ModelState.IsValid || !CanConfirmEmail())
            {
                return View("ConfirmEmailError");
            }

            var user = await UserManager.FindByIdAsync(model.UserId);
            if (user == null || !user.IsEnabled || !IsAccountEmailAllowed(user.Email))
            {
                return View("ConfirmEmailError");
            }

            bool alreadyConfirmed = user.EmailConfirmed;
            var result = await UserManager.ConfirmEmailAsync(user.Id, model.Code);
            if (!result.Succeeded)
            {
                return View("ConfirmEmailError");
            }

            if (!alreadyConfirmed)
            {
                await _auditService.LogEventAsync("Seguridad", "ConfirmEmailExitoso", true, user.Id, user.Email,
                    "Confirmación de correo completada.", ClientIp);
            }
            return View("ConfirmEmailSuccess");
        }

        //
        // GET: /Account/ForgotPassword
        [AllowAnonymous]
        public ActionResult ForgotPassword()
        {
            if (!_safetyGate.IsPublicRecoveryAllowed(DbContext, out string denialReason))
            {
                ViewBag.DenialReason = denialReason;
                return View("RecoveryDisabled");
            }
            return View(new ForgotPasswordViewModel());
        }

        //
        // POST: /Account/ForgotPassword
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> ForgotPassword(ForgotPasswordViewModel model)
        {
            if (!_safetyGate.IsPublicRecoveryAllowed(DbContext, out string denialReason))
            {
                ViewBag.DenialReason = denialReason;
                return View("RecoveryDisabled");
            }
            if (!ModelState.IsValid)
            {
                return View(model);
            }

            string clientIp = ClientIp;
            string ipKey = $"ForgotPassword_IP_{clientIp}";
            string accountKey = $"ForgotPassword_Account_{model.Email?.Trim().ToLowerInvariant()}";

            // Control de abuso atómico / Rate limiting separado por IP y cuenta (H04-A / RN-25)
            if (!_rateLimiter.TryAcquire(ipKey, 5, TimeSpan.FromMinutes(5), out TimeSpan ipRetryAfter))
            {
                ModelState.AddModelError(string.Empty, $"Ha realizado demasiadas solicitudes desde esta conexión. Por favor espere {Math.Ceiling(ipRetryAfter.TotalMinutes)} minuto(s) antes de intentar nuevamente.");
                return View(model);
            }

            if (!_rateLimiter.TryAcquire(accountKey, 3, TimeSpan.FromMinutes(5), out TimeSpan accountRetryAfter))
            {
                ModelState.AddModelError(string.Empty, $"Ha realizado demasiadas solicitudes para esta cuenta. Por favor espere {Math.Ceiling(accountRetryAfter.TotalMinutes)} minuto(s) antes de intentar nuevamente.");
                return View(model);
            }

            string normalizedEmail = _domainValidator.NormalizeEmail(model.Email);

            // Si el dominio no está autorizado, respuesta genérica para no revelar información
            if (!IsAccountEmailAllowed(normalizedEmail))
            {
                return View("ForgotPasswordConfirmation");
            }

            var user = await UserManager.FindByEmailAsync(normalizedEmail);
            // Protección contra enumeración de cuentas (RF-08 / D-03 / RN-25):
            // Si el usuario no existe o no ha confirmado su correo electrónico, respondemos con la misma confirmación genérica
            if (user == null || !user.IsEnabled || !user.EmailConfirmed)
            {
                await _auditService.LogEventAsync("Seguridad", "RecuperacionContraseñaSolicitada", false, null, normalizedEmail, "Solicitud de recuperación para correo no registrado o no confirmado.", clientIp);
                return View("ForgotPasswordConfirmation");
            }

            try
            {
                string code = await UserManager.GeneratePasswordResetTokenAsync(user.Id);
                string callbackUrl = AccountLink("ResetPassword", code);

                await UserManager.SendEmailAsync(
                    user.Id,
                    "EcoMix IA — Restablecimiento de contraseña",
                    $"<p>Estimado usuario de EcoMix IA,</p>" +
                    $"<p>Hemos recibido una solicitud para restablecer la contraseña de su cuenta asociada a <strong>{HttpUtility.HtmlEncode(user.Email)}</strong>.</p>" +
                    $"<p>Para establecer una nueva contraseña, haga clic en el siguiente enlace:</p>" +
                    $"<p><a href=\"{callbackUrl}\">Restablecer mi contraseña</a></p>" +
                    $"<p>Por motivos de seguridad, este enlace es temporal y de un solo uso.</p>" +
                    $"<p>Si usted no solicitó este cambio, puede ignorar este mensaje de forma segura; su contraseña actual continuará siendo válida.</p>");

                await _auditService.LogEventAsync("Seguridad", "RecuperacionContraseñaSolicitada", true, user.Id, user.Email, "Enlace de restablecimiento generado y enviado por correo.", clientIp);
            }
            catch (Exception)
            {
                Trace.WriteLine("[AccountController] No se confirmó el envío del enlace de recuperación.");
            }

            return View("ForgotPasswordConfirmation");
        }

        //
        // GET: /Account/ForgotPasswordConfirmation
        [AllowAnonymous]
        public ActionResult ForgotPasswordConfirmation()
        {
            return View();
        }

        //
        // GET: /Account/ResetPassword
        [AllowAnonymous]
        public ActionResult ResetPassword(string code)
        {
            ProtectTokenPage();
            if (!_safetyGate.IsPublicRecoveryAllowed(DbContext, out string denialReason))
            {
                ViewBag.DenialReason = denialReason;
                return View("RecoveryDisabled");
            }
            return View(new ResetPasswordViewModel { Code = code });
        }

        //
        // POST: /Account/ResetPassword
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> ResetPassword(ResetPasswordViewModel model)
        {
            ProtectTokenPage();
            if (!_safetyGate.IsPublicRecoveryAllowed(DbContext, out string denialReason))
            {
                ViewBag.DenialReason = denialReason;
                return View("RecoveryDisabled");
            }
            if (!ModelState.IsValid)
            {
                return View(model);
            }

            string clientIp = ClientIp;
            string normalizedEmail = _domainValidator.NormalizeEmail(model.Email);
            if (!_rateLimiter.TryAcquire($"ResetPassword_IP_{clientIp}", 5, TimeSpan.FromMinutes(5), out _)
                || !_rateLimiter.TryAcquire($"ResetPassword_Account_{normalizedEmail}", 3, TimeSpan.FromMinutes(5), out _))
            {
                ModelState.AddModelError(string.Empty, "Se alcanzó el límite de solicitudes. Intente nuevamente más tarde.");
                return View(model);
            }

            if (!IsAccountEmailAllowed(normalizedEmail))
            {
                return View("ResetPasswordConfirmation");
            }

            var passwordResult = await UserManager.PasswordValidator.ValidateAsync(model.Password);
            if (!passwordResult.Succeeded)
            {
                AddErrors(passwordResult);
                return View(model);
            }

            var user = await UserManager.FindByEmailAsync(normalizedEmail);
            if (user == null || !user.IsEnabled || !user.EmailConfirmed)
            {
                // Para no revelar si el correo existe, mostrar confirmación genérica
                await _auditService.LogEventAsync("Seguridad", "RestablecimientoContraseñaFallido", false, null, normalizedEmail, "La cuenta no es elegible para restablecer contraseña.", clientIp);
                return View("ResetPasswordConfirmation");
            }

            var result = await UserManager.ResetPasswordAsync(user.Id, model.Code, model.Password);
            if (result.Succeeded)
            {
                // Invalidar todas las sesiones activas anteriores cambiando el SecurityStamp
                await UserManager.UpdateSecurityStampAsync(user.Id);
                await _auditService.LogEventAsync("Seguridad", "RestablecimientoContraseñaExitoso", true, user.Id, user.Email, "Contraseña actualizada exitosamente; sesiones anteriores invalidadas.", clientIp);
                return View("ResetPasswordConfirmation");
            }

            await _auditService.LogEventAsync("Seguridad", "RestablecimientoContraseñaFallido", false, user.Id, user.Email, "Fallo al restablecer contraseña: token inválido o expirado.", clientIp);
            return View("ResetPasswordConfirmation");
        }

        //
        // GET: /Account/ResetPasswordConfirmation
        [AllowAnonymous]
        public ActionResult ResetPasswordConfirmation()
        {
            return View();
        }

        //
        // GET: /Account/ResendEmailConfirmation
        [AllowAnonymous]
        public ActionResult ResendEmailConfirmation()
        {
            if (!_safetyGate.IsPublicRecoveryAllowed(DbContext, out string denialReason))
            {
                ViewBag.DenialReason = denialReason;
                return View("RecoveryDisabled");
            }
            return View(new ResendEmailConfirmationViewModel());
        }

        //
        // POST: /Account/ResendEmailConfirmation
        [HttpPost]
        [AllowAnonymous]
        [ValidateAntiForgeryToken]
        public async Task<ActionResult> ResendEmailConfirmation(ResendEmailConfirmationViewModel model)
        {
            if (!_safetyGate.IsPublicRecoveryAllowed(DbContext, out string denialReason))
            {
                ViewBag.DenialReason = denialReason;
                return View("RecoveryDisabled");
            }
            if (!ModelState.IsValid)
            {
                return View(model);
            }

            string clientIp = ClientIp;
            string ipKey = $"ResendConfirmation_IP_{clientIp}";
            string accountKey = $"ResendConfirmation_Account_{model.Email?.Trim().ToLowerInvariant()}";

            // Control de frecuencia / Throttling separado (H04-A / RF-37 / RN-25)
            if (!_rateLimiter.TryAcquire(ipKey, 5, TimeSpan.FromMinutes(5), out TimeSpan ipRetryAfter))
            {
                ModelState.AddModelError(string.Empty, $"Ha realizado demasiadas solicitudes desde esta conexión. Por favor espere {Math.Ceiling(ipRetryAfter.TotalMinutes)} minuto(s) antes de solicitar otro enlace.");
                return View(model);
            }

            if (!_rateLimiter.TryAcquire(accountKey, 2, TimeSpan.FromMinutes(3), out TimeSpan accountRetryAfter))
            {
                ModelState.AddModelError(string.Empty, $"Ha solicitado reenvíos con demasiada frecuencia para esta cuenta. Por favor espere {Math.Ceiling(accountRetryAfter.TotalMinutes)} minuto(s) antes de solicitar otro enlace.");
                return View(model);
            }

            string normalizedEmail = _domainValidator.NormalizeEmail(model.Email);

            if (IsAccountEmailAllowed(normalizedEmail))
            {
                var user = await UserManager.FindByEmailAsync(normalizedEmail);
                // Si el usuario existe y todavía NO ha confirmado su correo, enviamos un nuevo token
                if (user != null && user.IsEnabled && !user.EmailConfirmed)
                {
                    try
                    {
                        string code = await UserManager.GenerateEmailConfirmationTokenAsync(user.Id);
                        string callbackUrl = AccountLink("ConfirmEmail", code, user.Id);

                        await UserManager.SendEmailAsync(
                            user.Id,
                            "EcoMix IA — Reenvío de confirmación de cuenta",
                            $"<p>Estimado usuario de EcoMix IA,</p>" +
                            $"<p>Se ha solicitado un nuevo enlace de activación para su cuenta asociada a <strong>{HttpUtility.HtmlEncode(user.Email)}</strong>.</p>" +
                            $"<p>Para confirmar su correo electrónico y activar su cuenta, haga clic en el siguiente enlace:</p>" +
                            $"<p><a href=\"{callbackUrl}\">Confirmar mi cuenta</a></p>" +
                            $"<p>Este enlace es válido por 24 horas.</p>");

                        await _auditService.LogEventAsync("Seguridad", "ReenvioConfirmacionSolicitado", true, user.Id, user.Email, "Reenvío de confirmación de cuenta generado.", clientIp);
                    }
                    catch (Exception)
                    {
                        Trace.WriteLine("[AccountController] No se confirmó el reenvío de activación.");
                    }
                }
            }

            // Respuesta pública genérica para prevenir enumeración de cuentas (RF-37)
            return View("ResendEmailConfirmationSent");
        }

        //
        // GET: /Account/ResendEmailConfirmationSent
        [AllowAnonymous]
        public ActionResult ResendEmailConfirmationSent()
        {
            return View();
        }

        private void AddErrors(IdentityResult result)
        {
            foreach (var error in result.Errors)
            {
                ModelState.AddModelError(string.Empty, error);
            }
        }
    }
}
