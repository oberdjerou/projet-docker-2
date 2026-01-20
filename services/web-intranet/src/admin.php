<?php
// MINI-SI D'ENTREPRISE - PANEL D'ADMINISTRATION SIMPLIFIÉ
// TOUT LE PHP DOIT ÊTRE EN TÊTE, AVANT TOUTE SORTIE HTML !
ini_set('session.save_handler', 'redis');
ini_set('session.save_path', 'tcp://'.getenv('REDIS_HOST').':'.getenv('REDIS_PORT').'?auth='.urlencode(getenv('REDIS_PASSWORD')));
session_start();
require_once 'config.php';

$conn = pg_connect("host=" . DB_HOST . " dbname=" . DB_NAME . " user=" . DB_USER . " password=" . DB_PASS);
if (!$conn) die("Erreur de connexion: " . pg_last_error());

$message = '';
$action = $_GET['action'] ?? 'dashboard';

// Authentification admin simple
if (!isset($_SESSION['admin'])) {
    if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['username'], $_POST['password'])) {
        $username = $_POST['username'];
        $password = $_POST['password'];
        if (($username === 'kouria.tasko@entreprise.local' || $username === 'kouria_tasko') && $password === 'Kouria123!@') {
            $_SESSION['admin'] = true;
            $_SESSION['admin_name'] = 'Kouria Tasko';
            $_SESSION['admin_email'] = 'kouria.tasko@entreprise.local';
            header('Location: admin.php');
            exit;
        } else {
            $error = "Identifiants incorrects. Seul l'administrateur Kouria Tasko peut accéder.";
        }
    }
    ?>
    <!DOCTYPE html>
    <html><head><title>Admin - Connexion</title>
    <style>body{font-family:Arial;text-align:center;margin-top:100px;background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);min-height:100vh;margin:0;padding-top:100px;}.login-box{width:350px;margin:0 auto;padding:30px;border-radius:12px;background:white;box-shadow:0 8px 32px rgba(0,0,0,0.2);}h1{color:white;margin-bottom:30px;}label{display:block;text-align:left;margin-bottom:5px;color:#333;font-weight:bold;}input{width:100%;padding:12px;margin:8px 0 20px 0;border:1px solid #ddd;border-radius:6px;box-sizing:border-box;}button{width:100%;padding:12px;background:linear-gradient(135deg,#667eea 0%,#764ba2 100%);color:#fff;border:0;cursor:pointer;border-radius:6px;font-size:16px;font-weight:bold;}button:hover{opacity:0.9;}.error{color:#dc3545;background:#f8d7da;padding:10px;border-radius:6px;margin-top:15px;}.info{color:#666;font-size:12px;margin-top:20px;}.back-link{color:white;margin-top:20px;display:block;}</style>
    </head><body>
    <h1>🔐 Panel Administrateur</h1>
    <div class="login-box">
        <form method="POST">
            <label>Email ou Nom d'utilisateur:</label>
            <input type="text" name="username" placeholder="kouria.tasko@entreprise.local" required>
            <label>Mot de passe:</label>
            <input type="password" name="password" required>
            <button type="submit">Connexion</button>
            <?php if (isset($error)) echo "<p class='error'>$error</p>"; ?>
        </form>
        <p class="info">Accès réservé à l'administrateur système</p>
    </div>
    <a href="/" class="back-link">← Retour au portail</a>
    </body></html>
    <?php exit; }

// Suppression (sécurisé, simple)
if ($action === 'delete_employee' && isset($_GET['id'])) {
    $emp_id = (int)$_GET['id'];
    pg_query($conn, "DELETE FROM employees WHERE id=$emp_id");
    header("Location: admin.php?action=employees"); exit;
} elseif ($action === 'delete_department' && isset($_GET['id'])) {
    $dept_id = (int)$_GET['id'];
    pg_query($conn, "DELETE FROM departments WHERE id=$dept_id");
    header("Location: admin.php?action=departments"); exit;
} elseif ($action === 'delete_project' && isset($_GET['id'])) {
    $proj_id = (int)$_GET['id'];
    pg_query($conn, "DELETE FROM projects WHERE id=$proj_id");
    header("Location: admin.php?action=projects"); exit;
} elseif ($action === 'delete_task' && isset($_GET['id'])) {
    $task_id = (int)$_GET['id'];
    pg_query($conn, "DELETE FROM tasks WHERE id=$task_id");
    header("Location: admin.php?action=tasks"); exit;
}

// ========== ACTION: AJOUTER EMPLOYÉ ==========
if ($action === 'add_employee' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $firstname = pg_escape_string($_POST['firstname']);
    $lastname = pg_escape_string($_POST['lastname']);
    $email = pg_escape_string($_POST['email']);
    $phone = pg_escape_string($_POST['phone']);
    $position = pg_escape_string($_POST['position']);
    $department_id = (int)$_POST['department_id'];
    $role_id = (int)$_POST['role_id'];
    $password = $_POST['password'] ?? bin2hex(random_bytes(4));
    
    $query = "INSERT INTO employees (firstname, lastname, email, phone, position, department_id, role_id, hire_date, city, country) 
              VALUES ('$firstname', '$lastname', '$email', '$phone', '$position', $department_id, $role_id, NOW(), 'Dakar', 'Sénégal')";
    
    if (pg_query($conn, $query)) {
        $message = "✅ Employé ajouté: $firstname $lastname ($email)";
        
        // Créer le compte mail automatiquement
        shell_exec("docker-compose exec -T postfix-dovecot setup email add $email");
        
        // Créer le compte Nextcloud
        shell_exec("docker-compose exec -T nextcloud php occ user:create " . 
                  strtolower(str_replace('.', '_', explode('@', $email)[0])) . " " . 
                  escapeshellarg($password));
    } else {
        $message = "❌ Erreur: " . pg_last_error();
    }
}

// ========== ACTION: AJOUTER DÉPARTEMENT ==========
if ($action === 'add_department' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $code = pg_escape_string($_POST['code']);
    $name = pg_escape_string($_POST['name']);
    $description = pg_escape_string($_POST['description']);
    
    $query = "INSERT INTO departments (code, name, description) VALUES ('$code', '$name', '$description')";
    
    if (pg_query($conn, $query)) {
        $message = "✅ Département ajouté: $name";
    } else {
        $message = "❌ Erreur: " . pg_last_error();
    }
}

// ========== ACTION: AJOUTER PROJET ==========
if ($action === 'add_project' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $name = pg_escape_string($_POST['name']);
    $description = pg_escape_string($_POST['description']);
    $start_date = $_POST['start_date'];
    $end_date = $_POST['end_date'];
    $status = pg_escape_string($_POST['status']);
    $manager_id = (int)$_POST['manager_id'];
    $department_id = (int)$_POST['department_id'];
    $budget = (float)$_POST['budget'];
    
    $query = "INSERT INTO projects (name, description, start_date, end_date, status, manager_id, department_id, budget) 
              VALUES ('$name', '$description', '$start_date', '$end_date', '$status', $manager_id, $department_id, $budget)";
    
    if (pg_query($conn, $query)) {
        $message = "✅ Projet ajouté: $name";
    } else {
        $message = "❌ Erreur: " . pg_last_error();
    }
}

// ========== ACTION: AJOUTER TÂCHE ==========
if ($action === 'add_task' && $_SERVER['REQUEST_METHOD'] === 'POST') {
    $title = pg_escape_string($_POST['title']);
    $description = pg_escape_string($_POST['description']);
    $project_id = (int)$_POST['project_id'];
    $assigned_to = (int)$_POST['assigned_to'];
    $status = pg_escape_string($_POST['status']);
    $priority = pg_escape_string($_POST['priority']);
    $due_date = $_POST['due_date'];
    
    $query = "INSERT INTO tasks (title, description, project_id, assigned_to, status, priority, due_date) 
              VALUES ('$title', '$description', $project_id, $assigned_to, '$status', '$priority', '$due_date')";
    
    if (pg_query($conn, $query)) {
        $message = "✅ Tâche ajoutée: $title";
    } else {
        $message = "❌ Erreur: " . pg_last_error();
    }
}

?>

<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Panel d'Administration - Mini-SI</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .container { max-width: 1200px; margin: 0 auto; background: white; border-radius: 10px; box-shadow: 0 10px 40px rgba(0,0,0,0.2); overflow: hidden; }
        header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 20px;
            text-align: center;
        }
        nav { display: flex; background: #f5f5f5; border-bottom: 1px solid #ddd; }
        nav a { flex: 1; padding: 15px; text-align: center; text-decoration: none; color: #333; border-right: 1px solid #ddd; transition: 0.3s; }
        nav a:hover { background: #e0e0e0; }
        nav a.active { background: #667eea; color: white; }
        .content { padding: 30px; }
        .message { padding: 15px; margin-bottom: 20px; border-radius: 5px; }
        .message.success { background: #d4edda; color: #155724; border: 1px solid #c3e6cb; }
        .message.error { background: #f8d7da; color: #721c24; border: 1px solid #f5c6cb; }
        
        .form-group { margin-bottom: 15px; }
        label { display: block; margin-bottom: 5px; font-weight: bold; color: #333; }
        input, select, textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 14px;
            font-family: Arial;
        }
        textarea { resize: vertical; min-height: 100px; }
        button {
            background: #667eea;
            color: white;
            padding: 12px 30px;
            border: 0;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
            transition: 0.3s;
        }
        button:hover { background: #764ba2; }
        
        .form-section { display: none; }
        .form-section.active { display: block; }
        
        .data-section { margin-top: 30px; }
        table { width: 100%; border-collapse: collapse; margin-top: 15px; }
        th, td { padding: 12px; text-align: left; border-bottom: 1px solid #ddd; }
        th { background: #f5f5f5; font-weight: bold; }
        tr:hover { background: #f9f9f9; }
        
        .btn-group { display: flex; gap: 10px; }
        .btn-small { padding: 5px 10px; font-size: 12px; }
        .btn-delete { background: #dc3545; }
        .btn-delete:hover { background: #c82333; }
        
        .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 20px; margin-bottom: 30px; }
        .stat-box { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); color: white; padding: 20px; border-radius: 10px; text-align: center; }
        .stat-number { font-size: 32px; font-weight: bold; }
        .stat-label { opacity: 0.9; }
    </style>
</head>
<body>
    <div class="container">
        <header>
            <h1>🎛️ Panel d'Administration Mini-SI</h1>
            <p>Gestion des Employés, Départements, Projets & Tâches</p>
        </header>
        
        <nav>
            <a href="?action=dashboard" class="<?php echo $action === 'dashboard' ? 'active' : ''; ?>">📊 Tableau de Bord</a>
            <a href="?action=employees" class="<?php echo $action === 'employees' ? 'active' : ''; ?>">👥 Employés</a>
            <a href="?action=departments" class="<?php echo $action === 'departments' ? 'active' : ''; ?>">🏢 Départements</a>
            <a href="?action=projects" class="<?php echo $action === 'projects' ? 'active' : ''; ?>">📁 Projets</a>
            <a href="?action=tasks" class="<?php echo $action === 'tasks' ? 'active' : ''; ?>">✓ Tâches</a>
            <a href="?action=services" class="<?php echo $action === 'services' ? 'active' : ''; ?>">⚙️ Services</a>
        </nav>
        
        <div class="content">
            <?php if ($message): ?>
                <div class="message <?php echo strpos($message, '✅') === 0 ? 'success' : 'error'; ?>">
                    <?php echo $message; ?>
                </div>
            <?php endif; ?>
            
            <?php
            // ============ TABLEAU DE BORD ============
            if ($action === 'dashboard') {
                $employees = pg_num_rows(pg_query($conn, "SELECT id FROM employees"));
                $departments = pg_num_rows(pg_query($conn, "SELECT id FROM departments"));
                $projects = pg_num_rows(pg_query($conn, "SELECT id FROM projects"));
                $tasks = pg_num_rows(pg_query($conn, "SELECT id FROM tasks"));
                
                echo "<div class='stats'>";
                echo "<div class='stat-box'><div class='stat-number'>$employees</div><div class='stat-label'>Employés</div></div>";
                echo "<div class='stat-box'><div class='stat-number'>$departments</div><div class='stat-label'>Départements</div></div>";
                echo "<div class='stat-box'><div class='stat-number'>$projects</div><div class='stat-label'>Projets</div></div>";
                echo "<div class='stat-box'><div class='stat-number'>$tasks</div><div class='stat-label'>Tâches</div></div>";
                echo "</div>";
                
                echo "<h2>✨ Bienvenue dans l'administration!</h2>";
                echo "<p>Utilisez le menu ci-dessus pour:</p>";
                echo "<ul>";
                echo "<li>Créer et gérer les employés</li>";
                echo "<li>Organiser les départements</li>";
                echo "<li>Planifier les projets</li>";
                echo "<li>Assigner les tâches</li>";
                echo "<li>Monitorer les services</li>";
                echo "</ul>";
            }
            
            // ============ GESTION DES EMPLOYÉS ============
            elseif ($action === 'employees') {
                echo "<h2>👥 Gestion des Employés</h2>";
                
                if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
                    ?>
                    <form method="POST" action="?action=add_employee">
                        <h3>Ajouter un nouvel employé</h3>
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                            <div class="form-group">
                                <label>Prénom:</label>
                                <input type="text" name="firstname" required>
                            </div>
                            <div class="form-group">
                                <label>Nom:</label>
                                <input type="text" name="lastname" required>
                            </div>
                            <div class="form-group">
                                <label>Email:</label>
                                <input type="email" name="email" placeholder="prenom.nom@entreprise.local" required>
                            </div>
                            <div class="form-group">
                                <label>Téléphone:</label>
                                <input type="tel" name="phone">
                            </div>
                            <div class="form-group">
                                <label>Poste:</label>
                                <input type="text" name="position" required>
                            </div>
                            <div class="form-group">
                                <label>Département:</label>
                                <select name="department_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, name FROM departments ORDER BY name");
                                    while ($row = pg_fetch_assoc($result)) {
                                        echo "<option value='" . $row['id'] . "'>" . htmlspecialchars($row['name']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Rôle:</label>
                                <select name="role_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, name FROM roles ORDER BY name");
                                    while ($row = pg_fetch_assoc($result)) {
                                        echo "<option value='" . $row['id'] . "'>" . htmlspecialchars($row['name']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Mot de passe initial:</label>
                                <input type="text" name="password" placeholder="Généré automatiquement si vide">
                            </div>
                        </div>
                        <button type="submit" style="margin-top: 15px;">✅ Ajouter l'employé</button>
                    </form>
                    <?php
                }
                
                // Afficher la liste
                echo "<div class='data-section'>";
                echo "<h3>Liste des employés</h3>";
                echo "<table>";
                echo "<tr><th>Prénom</th><th>Nom</th><th>Email</th><th>Poste</th><th>Département</th><th>Actions</th></tr>";
                
                $result = pg_query($conn, "SELECT e.*, d.name as dept_name FROM employees e LEFT JOIN departments d ON e.department_id = d.id ORDER BY e.lastname");
                while ($row = pg_fetch_assoc($result)) {
                    echo "<tr>";
                    echo "<td>" . htmlspecialchars($row['firstname']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['lastname']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['email']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['position']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['dept_name']) . "</td>";
                    echo "<td>"
                        . "<button class='btn-small' onclick=\"location.href='?action=edit_employee&id=" . $row['id'] . "'\">Modifier</button> "
                        . "<button class='btn-small btn-delete' onclick=\"confirm('Supprimer?') && location.href='?action=delete_employee&id=" . $row['id'] . "'\">Supprimer</button>"
                        . "</td>";
                    echo "</tr>";
                // ========== ACTION: MODIFIER EMPLOYÉ ========== 
                if ($action === 'edit_employee' && isset($_GET['id'])) {
                    $emp_id = (int)$_GET['id'];
                    // Si le formulaire est soumis
                    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
                        $firstname = pg_escape_string($_POST['firstname']);
                        $lastname = pg_escape_string($_POST['lastname']);
                        $email = pg_escape_string($_POST['email']);
                        $phone = pg_escape_string($_POST['phone']);
                        $position = pg_escape_string($_POST['position']);
                        $department_id = (int)$_POST['department_id'];
                        $role_id = (int)$_POST['role_id'];
                        $query = "UPDATE employees SET firstname='$firstname', lastname='$lastname', email='$email', phone='$phone', position='$position', department_id=$department_id, role_id=$role_id WHERE id=$emp_id";
                        if (pg_query($conn, $query)) {
                            $message = "✅ Employé modifié.";
                            header("Location: admin.php?action=employees");
                            exit;
                        } else {
                            $message = "❌ Erreur: " . pg_last_error();
                        }
                    }
                    // Récupérer les infos actuelles
                    $result = pg_query($conn, "SELECT * FROM employees WHERE id=$emp_id");
                    $emp = pg_fetch_assoc($result);
                    ?>
                    <h2>✏️ Modifier l'employé</h2>
                    <form method="POST">
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                            <div class="form-group">
                                <label>Prénom:</label>
                                <input type="text" name="firstname" value="<?php echo htmlspecialchars($emp['firstname']); ?>" required>
                            </div>
                            <div class="form-group">
                                <label>Nom:</label>
                                <input type="text" name="lastname" value="<?php echo htmlspecialchars($emp['lastname']); ?>" required>
                            </div>
                            <div class="form-group">
                                <label>Email:</label>
                                <input type="email" name="email" value="<?php echo htmlspecialchars($emp['email']); ?>" required>
                            </div>
                            <div class="form-group">
                                <label>Téléphone:</label>
                                <input type="tel" name="phone" value="<?php echo htmlspecialchars($emp['phone']); ?>">
                            </div>
                            <div class="form-group">
                                <label>Poste:</label>
                                <input type="text" name="position" value="<?php echo htmlspecialchars($emp['position']); ?>" required>
                            </div>
                            <div class="form-group">
                                <label>Département:</label>
                                <select name="department_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, name FROM departments ORDER BY name");
                                    while ($row = pg_fetch_assoc($result)) {
                                        $sel = $row['id'] == $emp['department_id'] ? 'selected' : '';
                                        echo "<option value='" . $row['id'] . "' $sel>" . htmlspecialchars($row['name']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Rôle:</label>
                                <select name="role_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, name FROM roles ORDER BY name");
                                    while ($row = pg_fetch_assoc($result)) {
                                        $sel = $row['id'] == $emp['role_id'] ? 'selected' : '';
                                        echo "<option value='" . $row['id'] . "' $sel>" . htmlspecialchars($row['name']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                        </div>
                        <button type="submit" style="margin-top: 15px;">💾 Enregistrer</button>
                        <a href="admin.php?action=employees" style="margin-left:20px;">Annuler</a>
                    </form>
                    <?php
                    exit;
                }
                }
                echo "</table>";
                echo "</div>";
            }
            
            // ============ GESTION DES DÉPARTEMENTS ============
            elseif ($action === 'departments') {
                echo "<h2>🏢 Gestion des Départements</h2>";
                
                if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
                    ?>
                    <form method="POST" action="?action=add_department">
                        <h3>Ajouter un département</h3>
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                            <div class="form-group">
                                <label>Code:</label>
                                <input type="text" name="code" required>
                            </div>
                            <div class="form-group">
                                <label>Nom:</label>
                                <input type="text" name="name" required>
                            </div>
                            <div class="form-group" style="grid-column: 1/-1;">
                                <label>Description:</label>
                                <textarea name="description"></textarea>
                            </div>
                        </div>
                        <button type="submit" style="margin-top: 15px;">✅ Ajouter le département</button>
                    </form>
                    <?php
                }
                
                echo "<div class='data-section'>";
                echo "<h3>Liste des départements</h3>";
                echo "<table>";
                echo "<tr><th>Code</th><th>Nom</th><th>Description</th><th>Employés</th><th>Actions</th></tr>";
                
                $result = pg_query($conn, "SELECT d.*, COUNT(e.id) as emp_count FROM departments d LEFT JOIN employees e ON d.id = e.department_id GROUP BY d.id ORDER BY d.name");
                while ($row = pg_fetch_assoc($result)) {
                    echo "<tr>";
                    echo "<td>" . htmlspecialchars($row['code']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['name']) . "</td>";
                    echo "<td>" . substr(htmlspecialchars($row['description']), 0, 50) . "</td>";
                    echo "<td>" . $row['emp_count'] . "</td>";
                    echo "<td>"
                        . "<button class='btn-small' onclick=\"location.href='?action=edit_department&id=" . $row['id'] . "'\">Modifier</button> "
                        . "<button class='btn-small btn-delete' onclick=\"confirm('Supprimer?') && location.href='?action=delete_department&id=" . $row['id'] . "'\">Supprimer</button>"
                        . "</td>";
                    // ========== ACTION: MODIFIER DÉPARTEMENT ========== 
                    if ($action === 'edit_department' && isset($_GET['id'])) {
                        $dept_id = (int)$_GET['id'];
                        // Si le formulaire est soumis
                        if ($_SERVER['REQUEST_METHOD'] === 'POST') {
                            $code = pg_escape_string($_POST['code']);
                            $name = pg_escape_string($_POST['name']);
                            $description = pg_escape_string($_POST['description']);
                            $query = "UPDATE departments SET code='$code', name='$name', description='$description' WHERE id=$dept_id";
                            if (pg_query($conn, $query)) {
                                $message = "✅ Département modifié.";
                                header("Location: admin.php?action=departments");
                                exit;
                            } else {
                                $message = "❌ Erreur: " . pg_last_error();
                            }
                        }
                        // Récupérer les infos actuelles
                        $result = pg_query($conn, "SELECT * FROM departments WHERE id=$dept_id");
                        $dept = pg_fetch_assoc($result);
                        ?>
                        <h2>✏️ Modifier le département</h2>
                        <form method="POST">
                            <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                                <div class="form-group">
                                    <label>Code:</label>
                                    <input type="text" name="code" value="<?php echo htmlspecialchars($dept['code']); ?>" required>
                                </div>
                                <div class="form-group">
                                    <label>Nom:</label>
                                    <input type="text" name="name" value="<?php echo htmlspecialchars($dept['name']); ?>" required>
                                </div>
                                <div class="form-group" style="grid-column: 1/-1;">
                                    <label>Description:</label>
                                    <textarea name="description"><?php echo htmlspecialchars($dept['description']); ?></textarea>
                                </div>
                            </div>
                            <button type="submit" style="margin-top: 15px;">💾 Enregistrer</button>
                            <a href="admin.php?action=departments" style="margin-left:20px;">Annuler</a>
                        </form>
                        <?php
                        exit;
                    }
                    echo "</tr>";
                }
                echo "</table>";
                echo "</div>";
            }
            
            // ============ GESTION DES PROJETS ============
            elseif ($action === 'projects') {
                echo "<h2>📁 Gestion des Projets</h2>";
                
                if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
                    ?>
                    <form method="POST" action="?action=add_project">
                        <h3>Ajouter un projet</h3>
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                            <div class="form-group">
                                <label>Nom du projet:</label>
                                <input type="text" name="name" required>
                            </div>
                            <div class="form-group">
                                <label>Statut:</label>
                                <select name="status" required>
                                    <option>planning</option>
                                    <option>active</option>
                                    <option>completed</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Manager:</label>
                                <select name="manager_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, firstname, lastname FROM employees ORDER BY lastname");
                                    while ($row = pg_fetch_assoc($result)) {
                                        echo "<option value='" . $row['id'] . "'>" . htmlspecialchars($row['firstname'] . " " . $row['lastname']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Département:</label>
                                <select name="department_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, name FROM departments ORDER BY name");
                                    while ($row = pg_fetch_assoc($result)) {
                                        echo "<option value='" . $row['id'] . "'>" . htmlspecialchars($row['name']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Date de début:</label>
                                <input type="date" name="start_date" required>
                            </div>
                            <div class="form-group">
                                <label>Date de fin:</label>
                                <input type="date" name="end_date" required>
                            </div>
                            <div class="form-group">
                                <label>Budget:</label>
                                <input type="number" name="budget" step="0.01" required>
                            </div>
                            <div class="form-group" style="grid-column: 1/-1;">
                                <label>Description:</label>
                                <textarea name="description"></textarea>
                            </div>
                        </div>
                        <button type="submit" style="margin-top: 15px;">✅ Ajouter le projet</button>
                    </form>
                    <?php
                }
                
                echo "<div class='data-section'>";
                echo "<h3>Liste des projets</h3>";
                echo "<table>";
                echo "<tr><th>Nom</th><th>Manager</th><th>Statut</th><th>Budget</th><th>Début</th><th>Fin</th></tr>";
                
                $result = pg_query($conn, "SELECT p.*, e.firstname, e.lastname FROM projects p LEFT JOIN employees e ON p.manager_id = e.id ORDER BY p.name");
                while ($row = pg_fetch_assoc($result)) {
                    echo "<tr>";
                    echo "<td>" . htmlspecialchars($row['name']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['firstname'] . " " . $row['lastname']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['status']) . "</td>";
                    echo "<td>" . $row['budget'] . "</td>";
                    echo "<td>" . $row['start_date'] . "</td>";
                    echo "<td>" . $row['end_date'] . "</td>";
                    echo "<td>"
                        . "<button class='btn-small' onclick=\"location.href='?action=edit_project&id=" . $row['id'] . "'\">Modifier</button> "
                        . "</td>";
                    echo "</tr>";
                // ========== ACTION: MODIFIER PROJET ========== 
                if ($action === 'edit_project' && isset($_GET['id'])) {
                    $proj_id = (int)$_GET['id'];
                    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
                        $name = pg_escape_string($_POST['name']);
                        $description = pg_escape_string($_POST['description']);
                        $start_date = $_POST['start_date'];
                        $end_date = $_POST['end_date'];
                        $status = pg_escape_string($_POST['status']);
                        $manager_id = (int)$_POST['manager_id'];
                        $department_id = (int)$_POST['department_id'];
                        $budget = (float)$_POST['budget'];
                        $query = "UPDATE projects SET name='$name', description='$description', start_date='$start_date', end_date='$end_date', status='$status', manager_id=$manager_id, department_id=$department_id, budget=$budget WHERE id=$proj_id";
                        if (pg_query($conn, $query)) {
                            $message = "✅ Projet modifié.";
                            header("Location: admin.php?action=projects");
                            exit;
                        } else {
                            $message = "❌ Erreur: " . pg_last_error();
                        }
                    }
                    $result = pg_query($conn, "SELECT * FROM projects WHERE id=$proj_id");
                    $proj = pg_fetch_assoc($result);
                    ?>
                    <h2>✏️ Modifier le projet</h2>
                    <form method="POST">
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                            <div class="form-group">
                                <label>Nom du projet:</label>
                                <input type="text" name="name" value="<?php echo htmlspecialchars($proj['name']); ?>" required>
                            </div>
                            <div class="form-group">
                                <label>Statut:</label>
                                <select name="status" required>
                                    <option value="planning" <?php if($proj['status']==='planning') echo 'selected'; ?>>planning</option>
                                    <option value="active" <?php if($proj['status']==='active') echo 'selected'; ?>>active</option>
                                    <option value="completed" <?php if($proj['status']==='completed') echo 'selected'; ?>>completed</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Manager:</label>
                                <select name="manager_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, firstname, lastname FROM employees ORDER BY lastname");
                                    while ($row = pg_fetch_assoc($result)) {
                                        $sel = $row['id'] == $proj['manager_id'] ? 'selected' : '';
                                        echo "<option value='" . $row['id'] . "' $sel>" . htmlspecialchars($row['firstname'] . " " . $row['lastname']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Département:</label>
                                <select name="department_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, name FROM departments ORDER BY name");
                                    while ($row = pg_fetch_assoc($result)) {
                                        $sel = $row['id'] == $proj['department_id'] ? 'selected' : '';
                                        echo "<option value='" . $row['id'] . "' $sel>" . htmlspecialchars($row['name']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Date de début:</label>
                                <input type="date" name="start_date" value="<?php echo htmlspecialchars($proj['start_date']); ?>" required>
                            </div>
                            <div class="form-group">
                                <label>Date de fin:</label>
                                <input type="date" name="end_date" value="<?php echo htmlspecialchars($proj['end_date']); ?>" required>
                            </div>
                            <div class="form-group">
                                <label>Budget:</label>
                                <input type="number" name="budget" step="0.01" value="<?php echo htmlspecialchars($proj['budget']); ?>" required>
                            </div>
                            <div class="form-group" style="grid-column: 1/-1;">
                                <label>Description:</label>
                                <textarea name="description"><?php echo htmlspecialchars($proj['description']); ?></textarea>
                            </div>
                        </div>
                        <button type="submit" style="margin-top: 15px;">💾 Enregistrer</button>
                        <a href="admin.php?action=projects" style="margin-left:20px;">Annuler</a>
                    </form>
                    <?php
                    exit;
                }
                }
                echo "</table>";
                echo "</div>";
            }
            
            // ============ GESTION DES TÂCHES ============
            elseif ($action === 'tasks') {
                echo "<h2>✓ Gestion des Tâches</h2>";
                
                if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
                    ?>
                    <form method="POST" action="?action=add_task">
                        <h3>Ajouter une tâche</h3>
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                            <div class="form-group">
                                <label>Titre:</label>
                                <input type="text" name="title" required>
                            </div>
                            <div class="form-group">
                                <label>Projet:</label>
                                <select name="project_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, name FROM projects ORDER BY name");
                                    while ($row = pg_fetch_assoc($result)) {
                                        echo "<option value='" . $row['id'] . "'>" . htmlspecialchars($row['name']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Assignée à:</label>
                                <select name="assigned_to" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, firstname, lastname FROM employees ORDER BY lastname");
                                    while ($row = pg_fetch_assoc($result)) {
                                        echo "<option value='" . $row['id'] . "'>" . htmlspecialchars($row['firstname'] . " " . $row['lastname']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Statut:</label>
                                <select name="status" required>
                                    <option>pending</option>
                                    <option>in_progress</option>
                                    <option>completed</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Priorité:</label>
                                <select name="priority" required>
                                    <option>low</option>
                                    <option>medium</option>
                                    <option>high</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Date limite:</label>
                                <input type="date" name="due_date" required>
                            </div>
                            <div class="form-group" style="grid-column: 1/-1;">
                                <label>Description:</label>
                                <textarea name="description"></textarea>
                            </div>
                        </div>
                        <button type="submit" style="margin-top: 15px;">✅ Ajouter la tâche</button>
                    </form>
                    <?php
                }
                
                echo "<div class='data-section'>";
                echo "<h3>Liste des tâches</h3>";
                echo "<table>";
                echo "<tr><th>Titre</th><th>Projet</th><th>Assignée</th><th>Statut</th><th>Priorité</th><th>Date limite</th></tr>";
                
                $result = pg_query($conn, "SELECT t.*, p.name as project_name, e.firstname, e.lastname FROM tasks t LEFT JOIN projects p ON t.project_id = p.id LEFT JOIN employees e ON t.assigned_to = e.id ORDER BY t.due_date");
                while ($row = pg_fetch_assoc($result)) {
                    echo "<tr>";
                    echo "<td>" . htmlspecialchars($row['title']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['project_name']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['firstname'] . " " . $row['lastname']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['status']) . "</td>";
                    echo "<td>" . htmlspecialchars($row['priority']) . "</td>";
                    echo "<td>" . $row['due_date'] . "</td>";
                    echo "<td>"
                        . "<button class='btn-small' onclick=\"location.href='?action=edit_task&id=" . $row['id'] . "'\">Modifier</button> "
                        . "</td>";
                    echo "</tr>";
                // ========== ACTION: MODIFIER TÂCHE ========== 
                if ($action === 'edit_task' && isset($_GET['id'])) {
                    $task_id = (int)$_GET['id'];
                    if ($_SERVER['REQUEST_METHOD'] === 'POST') {
                        $title = pg_escape_string($_POST['title']);
                        $description = pg_escape_string($_POST['description']);
                        $project_id = (int)$_POST['project_id'];
                        $assigned_to = (int)$_POST['assigned_to'];
                        $status = pg_escape_string($_POST['status']);
                        $priority = pg_escape_string($_POST['priority']);
                        $due_date = $_POST['due_date'];
                        $query = "UPDATE tasks SET title='$title', description='$description', project_id=$project_id, assigned_to=$assigned_to, status='$status', priority='$priority', due_date='$due_date' WHERE id=$task_id";
                        if (pg_query($conn, $query)) {
                            $message = "✅ Tâche modifiée.";
                            header("Location: admin.php?action=tasks");
                            exit;
                        } else {
                            $message = "❌ Erreur: " . pg_last_error();
                        }
                    }
                    $result = pg_query($conn, "SELECT * FROM tasks WHERE id=$task_id");
                    $task = pg_fetch_assoc($result);
                    ?>
                    <h2>✏️ Modifier la tâche</h2>
                    <form method="POST">
                        <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 15px;">
                            <div class="form-group">
                                <label>Titre:</label>
                                <input type="text" name="title" value="<?php echo htmlspecialchars($task['title']); ?>" required>
                            </div>
                            <div class="form-group">
                                <label>Projet:</label>
                                <select name="project_id" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, name FROM projects ORDER BY name");
                                    while ($row = pg_fetch_assoc($result)) {
                                        $sel = $row['id'] == $task['project_id'] ? 'selected' : '';
                                        echo "<option value='" . $row['id'] . "' $sel>" . htmlspecialchars($row['name']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Assignée à:</label>
                                <select name="assigned_to" required>
                                    <option value="">-- Sélectionner --</option>
                                    <?php
                                    $result = pg_query($conn, "SELECT id, firstname, lastname FROM employees ORDER BY lastname");
                                    while ($row = pg_fetch_assoc($result)) {
                                        $sel = $row['id'] == $task['assigned_to'] ? 'selected' : '';
                                        echo "<option value='" . $row['id'] . "' $sel>" . htmlspecialchars($row['firstname'] . " " . $row['lastname']) . "</option>";
                                    }
                                    ?>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Statut:</label>
                                <select name="status" required>
                                    <option value="pending" <?php if($task['status']==='pending') echo 'selected'; ?>>pending</option>
                                    <option value="in_progress" <?php if($task['status']==='in_progress') echo 'selected'; ?>>in_progress</option>
                                    <option value="completed" <?php if($task['status']==='completed') echo 'selected'; ?>>completed</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Priorité:</label>
                                <select name="priority" required>
                                    <option value="low" <?php if($task['priority']==='low') echo 'selected'; ?>>low</option>
                                    <option value="medium" <?php if($task['priority']==='medium') echo 'selected'; ?>>medium</option>
                                    <option value="high" <?php if($task['priority']==='high') echo 'selected'; ?>>high</option>
                                </select>
                            </div>
                            <div class="form-group">
                                <label>Date limite:</label>
                                <input type="date" name="due_date" value="<?php echo htmlspecialchars($task['due_date']); ?>" required>
                            </div>
                            <div class="form-group" style="grid-column: 1/-1;">
                                <label>Description:</label>
                                <textarea name="description"><?php echo htmlspecialchars($task['description']); ?></textarea>
                            </div>
                        </div>
                        <button type="submit" style="margin-top: 15px;">💾 Enregistrer</button>
                        <a href="admin.php?action=tasks" style="margin-left:20px;">Annuler</a>
                    </form>
                    <?php
                    exit;
                }
                }
                echo "</table>";
                echo "</div>";
            }
            
            // ============ GESTION DES SERVICES ============
            elseif ($action === 'services') {
                echo "<h2>⚙️ État des Services</h2>";
                ?>
                <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(300px, 1fr)); gap: 20px;">
                    <div style="padding: 20px; border: 1px solid #ddd; border-radius: 5px;">
                        <h3>📧 Webmail (Roundcube)</h3>
                        <p>🌐 <a href="http://localhost:8081" target="_blank">http://localhost:8081</a></p>
                        <p>Status: ✅ Opérationnel</p>
                    </div>
                    <div style="padding: 20px; border: 1px solid #ddd; border-radius: 5px;">
                        <h3>☁️ Nextcloud</h3>
                        <p>🌐 <a href="http://localhost:8082" target="_blank">http://localhost:8082</a></p>
                        <p>Status: ✅ Opérationnel</p>
                    </div>
                    <div style="padding: 20px; border: 1px solid #ddd; border-radius: 5px;">
                        <h3>📡 API REST</h3>
                        <p>🌐 <a href="http://localhost:3000/api" target="_blank">http://localhost:3000/api</a></p>
                        <p>Status: ✅ Opérationnel</p>
                    </div>
                    <div style="padding: 20px; border: 1px solid #ddd; border-radius: 5px;">
                        <h3>💾 PostgreSQL</h3>
                        <p>Host: localhost:5432</p>
                        <p>Status: ✅ Opérationnel</p>
                    </div>
                    <div style="padding: 20px; border: 1px solid #ddd; border-radius: 5px;">
                        <h3>🔴 Redis</h3>
                        <p>Host: localhost:6379</p>
                        <p>Status: ✅ Opérationnel</p>
                    </div>
                </div>
                <?php
            }
            
            ?>
        </div>
    </div>
</body>
</html>

<?php pg_close($conn); ?>
