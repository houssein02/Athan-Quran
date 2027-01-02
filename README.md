# Athan Pro — مشروع Xcode

تطبيق SwiftUI واحد يعمل على **iPhone** و **Apple TV** (tvOS 16 / iOS 16 أو أحدث).

## Version 1.8.4 — iPhone uniquement : lecteur audio Liquid Glass

Demandé par Hosit le 2 janvier 2027 : les barres de lecture en cours (Coran et Écoute/récitation) passent en Liquid Glass natif iOS 26+ (verre teinté émeraude interactif, bord doré fin, coins arrondis), repli matériau translucide système sur iOS plus ancien, lisible en clair et en sombre. Boutons lecture/pause/reprise, précédent/suivant et arrêt inchangés ; lecture arrière-plan et écran verrouillé inchangés (AudioPlayerManager non touché). iPhone : version 1.8.4 build 18, Bundle ID inchangé `com.hosit.adhanquran`, widget gardé. Apple TV inchangée (1.7.0 build 13, fond carte gardé), Android non touché, pack hors ligne inchangé. Le workflow vérifie version 1.8.4 build 18 côté iPhone, 1.7.0 build 13 côté Apple TV.

## Version 1.8.3 — iPhone uniquement : noms des prières à droite

Correction demandée par Hosit (photo du 31 décembre 2026) : dans l'onglet Horaires et sur l'Accueil, les lignes de prière sont de droite vers la gauche, icône et nom de la prière à droite, iqama et heure à gauche, heure toujours en 24 h de gauche vers la droite (07:24). Ligne du vendredi et prochaine prière de la grande carte aussi. Compte à rebours inchangé (Heure : Minute : Seconde). Calendrier 1.8.2 gardé. iPhone : version 1.8.3 build 17, Bundle ID inchangé `com.hosit.adhanquran`, widget gardé, tout le reste gardé. Apple TV inchangée (1.7.0 build 13, déjà de droite vers la gauche), pack hors ligne en 16 morceaux inchangé. Le workflow vérifie version 1.8.3 build 17 et widget présent côté iPhone, 1.7.0 build 13 sans widget côté Apple TV.

## Version 1.8.2 — iPhone uniquement : petit calendrier dans l'onglet Horaires

Comme Android : dans l'onglet Horaires de prière, petit calendrier avec flèches < > pour changer de mois, bouton اليوم / Aujourd'hui, jours lundi à dimanche, chiffres normaux. Choisir une date affiche les horaires de cette date calculés hors ligne, avec sa date hijri et grégorienne ; compte à rebours seulement aujourd'hui. Guyancourt UMG gardé (réglages mosquée, iqama, Isha fixe d'hiver selon le mois choisi), vendredi 12:20 et 13:15 les vendredis. Notifications, adhan et widget toujours sur aujourd'hui. iPhone : version 1.8.2 build 16, Bundle ID inchangé `com.hosit.adhanquran`, widget 1.8.1 corrigé gardé, tout le reste gardé. Apple TV inchangée (1.7.0 build 13, aucun calendrier, aucun widget), pack hors ligne en 16 morceaux inchangé. Le workflow vérifie version 1.8.2 build 16 et widget présent côté iPhone, 1.7.0 build 13 sans widget côté Apple TV.

## Version 1.8.1 — iPhone uniquement : widgets refaits à la bonne taille

Correction de la 1.8.0 : sur le widget moyen, les 6 lignes d'horaires étaient trop hautes et le haut et le bas étaient coupés (الفجر et العشاء coupés, lieu et compte à rebours coupés). Les 3 tailles écran d'accueil sont refaites en compact, rien de coupé : moyen (prochaine prière, heure, compte à rebours, 6 horaires visibles, lieu court « Guyancourt UMG »), petit et grand vérifiés, écran verrouillé vérifié. iPhone : version 1.8.1 build 15, Bundle ID inchangé, widget Guyancourt UMG, design vert émeraude et doré, tout le reste gardé. Apple TV inchangée (1.7.0 build 13, aucun widget), pack hors ligne en 16 morceaux inchangé. Le workflow vérifie version 1.8.1 build 15 et widget présent côté iPhone, 1.7.0 build 13 sans widget côté Apple TV.

## Version 1.8.0 — iPhone uniquement : widgets écran d'accueil et écran verrouillé

Apple TV inchangée (version 1.7.0 build 13 côté tvOS, aucun widget, mêmes écrans). iPhone : version 1.8.0 build 14, Bundle ID inchangé `com.hosit.adhanquran`, extension widget séparée `com.hosit.adhanquran.widget` embarquée dans l'application iPhone seulement.

- **Widget écran d'accueil, 3 tailles** : petit (prochaine prière, heure, compte à rebours vivant, date hijri), moyen (prochaine prière + horaires du jour), grand (prochaine prière en grand, horaires du jour avec iqama, vendredi 12:20 et 13:15 à Guyancourt). Design vert émeraude et doré comme l'application, heures en 24 h de gauche vers la droite.
- **Widget écran verrouillé** : rectangulaire (prochaine prière, heure, compte à rebours), circulaire (heure et nom), en ligne (nom et heure).
- **Mise à jour à chaque prière** : timeline avec une entrée à chaque prière et à minuit sur 3 jours, compte à rebours défilant tout seul entre les entrées, rechargement demandé à chaque ouverture de l'application et à chaque changement de réglage.
- **Calcul sans internet dans le widget** : même méthode que l'application (17 méthodes), Guyancourt UMG prioritaire selon les réglages de la mosquée comme Mawaqit (Fajr -4, Dhuhr +5, Maghrib +3, Isha fixe 19:30 en hiver, iqama, vendredi). L'application écrit un instantané de la ville choisie (coordonnées, fuseau, méthode, langue) pour le widget ; tout le reste de la 1.7.0 est gardé, pack hors ligne en 16 morceaux inchangé.
- **Limite honnête** : aucun droit (entitlement) de groupe d'applications n'est déclaré, exprès, pour ne pas risquer l'installation avec Signulous. Le widget affiche donc Guyancourt UMG ; la ville choisie dans l'application n'arrivera au widget que si l'application est un jour signée avec un compte développeur et le groupe `group.com.hosit.adhanquran` activé des deux côtés, sans changer le code. Ajout du widget : appui long sur l'écran d'accueil, +, Athan Pro ; écran verrouillé : appui long, Personnaliser, ajouter Athan Pro.
- Le workflow Build IPA vérifie : version 1.8.0 build 14 et widget WidgetKit présent dans l'IPA iPhone, version 1.7.0 build 13 et aucun widget dans l'IPA Apple TV, pack hors ligne reconstruit et vérifié comme avant.

## Version 1.7.0 — iPhone uniquement : tout sans internet, comme Android 1.2

L'iPhone fonctionne entièrement sans internet. Apple TV inchangée (mêmes écrans, mêmes sources en ligne, dossier Offline exclu de la fabrication tvOS).

**Sans internet dès l'installation :**

- **Horaires de prière calculés dans l'application** : 17 méthodes, Guyancourt UMG selon les réglages de la mosquée comme Mawaqit (Fajr -4, Dhuhr +5, Maghrib +3, Isha fixe 19:30 en hiver, iqama, vendredi 12:20 et 13:15), recherche parmi 19 661 villes du monde embarquées avec fuseau de chaque ville, GPS, date hijri calculée dans l'appareil, notifications avec le son de l'adhan du muezzin choisi. Mawaqit seulement en bonus si internet, jamais obligatoire ni bloquant : les horaires calculés s'affichent tout de suite.
- **604 pages du Coran embarquées** : mushaf Madani tajwid beige pleine largeur, flèches masquables au clic, couleur d'arrière-plan au choix (sombre par inversion), zoom pincement et double toucher, swipe.
- **Texte du Coran + traduction française des 6 236 versets embarqués** (Muhammad Hamidullah) : traduction par page et recherche hors ligne dans le texte arabe et la traduction (index, onglet Recherche).
- **Tous les hadiths embarqués** : 17 collections, 50 759 hadiths, صحيح البخاري (7 277) et صحيح مسلم (7 459) complets en premier, recherche hors ligne. حصن المسلم, calendrier hijri + grégorien, signets, réglages et thèmes déjà hors ligne.
- **Adhan complet des 13 muezzins embarqué** : écoute, adhan manuel, automatique et plein écran sans internet.
- **Audio embarqué** : Al-Fatiha + Juz Amma (sourates 1 et 78 à 114), voix de العفاسي, 571 versets, lecture hors ligne immédiate, arrière-plan et écran verrouillé.

**À télécharger une fois avec internet, dit honnêtement dans l'application :**

- Le reste des 19 lecteurs, sourate par sourate (bouton de téléchargement à côté de chaque sourate) ou lecteur entier, dans l'onglet التلاوة. Progression en %, coche ✓ quand la sourate est prête sans internet, compteur x/114, suppression par sourate, par lecteur ou de tout l'audio téléchargé (Réglages, carte Sans internet, avec la taille téléchargée). Une fois téléchargé, lecture sans internet, y compris bouton استماع de la page du Coran, arrière-plan et écran verrouillé.
- Un lecteur complet embarqué dès l'installation est impossible dans une application raisonnable : plus d'1 Go. C'est écrit dans l'onglet Écoute et les Réglages.
- **Corrections demandées par Hosit le 30 décembre 2026 au soir (iPhone uniquement)** : Accueil et Horaires, heure bien horizontale en 24 h de gauche vers la droite, arabe et français (compte à rebours Heure : Minute : Seconde, aucun libellé coupé comme Se-conde ou Adha-n) ; Coran, flèches < à gauche et > à droite, sens livre arabe (< = page suivante, > = page précédente), flèches masquables au clic gardées. Apple TV inchangée.
- **Dépôt GitHub** : les données hors ligne (1 208 fichiers, ~122 Mo compressées) sont déposées en 16 morceaux de 8 Mo dans `offline-parts/` ; le workflow Build IPA les reconstruit, vérifie l'empreinte SHA-256, les extrait dans `AdhanQuran/Offline` puis compile. L'IPA iPhone final contient donc tout le pack hors ligne dès l'installation ; dans l'application, le téléchargement une fois concerne le reste des 19 lecteurs (progression, coche, suppression).
- L'application iPhone devient grosse : environ 170 Mo de projet, IPA estimé autour de 130 Mo. C'est le prix du tout hors ligne.

Limites honnêtes : pas de vrai iPhone ni de toolchain Swift ici, vrai test = fabrication GitHub Actions iOS + tvOS puis essai chez Hosit, surtout calcul des horaires, pages embarquées, téléchargement audio et lecture hors ligne. Horaires calculés à 1-2 minutes près selon la méthode (Asr Guyancourt 14:47 calculé contre 14:46 sur Mawaqit le 30 décembre 2026 ; avec internet, Mawaqit corrige). Notifications programmées pour aujourd'hui et demain aux mêmes heures, reprogrammées à chaque ouverture, comme avant.

## الإصدار 1.7.0 — آيفون فقط: كل شيء بدون إنترنت، مثل أندرويد 1.2

الآيفون يعمل كاملًا بدون إنترنت. Apple TV لا تتغير.

**بدون إنترنت من أول تثبيت:**

- **مواقيت الصلاة محسوبة في التطبيق**: 17 طريقة حساب، Guyancourt حسب إعدادات المسجد في Mawaqit (الفجر -4، الظهر +5، المغرب +3، العشاء ثابتة 19:30 في الشتاء، الإقامة، الجمعة 12:20 و13:15)، بحث في 19661 مدينة في العالم داخل التطبيق مع توقيت كل مدينة، الموقع GPS، التاريخ الهجري محسوب في الجهاز، والإشعارات بصوت أذان المؤذن المختار. Mawaqit زيادة فقط مع الإنترنت، ليست إجبارية ولا تعطّل شيئًا.
- **604 صفحات من القرآن داخل التطبيق**: مصحف مدني بالتجويد الملون بيج بعرض كامل، الأسهم تختفي بالنقر، لون الخلفية بالاختيار، التكبير بالقرص واللمس مرتين.
- **نص القرآن والترجمة الفرنسية للآيات الـ6236 داخل التطبيق**: ترجمة كل صفحة وبحث بدون إنترنت في النص العربي والترجمة.
- **جميع الأحاديث داخل التطبيق**: 17 كتابًا و50759 حديثًا، صحيح البخاري ومسلم كاملان أولًا، وبحث بدون إنترنت. وحصن المسلم والتقويم الهجري والعلامات والإعدادات كما هي.
- **الأذان الكامل للمؤذنين الـ13 داخل التطبيق** ويعمل بدون إنترنت.
- **صوت داخل التطبيق**: الفاتحة وجزء عم بصوت العفاسي، 571 آية، تلاوة بدون إنترنت فورًا وفي الخلفية وعلى شاشة القفل.

**يُنزّل مرة واحدة بالإنترنت، بصراحة داخل التطبيق:**

- بقية المقرئين الـ19، سورة سورة أو مقرئ كامل، من تبويب التلاوة. تقدم التنزيل بالنسبة، وعلامة ✓ عندما تجهز السورة بدون إنترنت، وعداد x/114، وحذف بالسورة أو بالمقرئ أو كل الصوت المنزّل من الإعدادات. بعد التنزيل تعمل التلاوة بدون إنترنت وفي الخلفية وعلى شاشة القفل.
- مقرئ كامل داخل التطبيق من الأول غير ممكن: أكثر من 1 غيغابايت. هذا مكتوب في تبويب التلاوة والإعدادات.
- التطبيق أصبح كبيرًا: نحو 170 ميغابايت مشروعًا، وملف IPA نحو 130 ميغابايت تقديرًا. هذا ثمن العمل الكامل بدون إنترنت.

حدود بصراحة: لا آيفون حقيقي ولا أدوات Swift هنا، الاختبار الحقيقي هو بناء GitHub ثم التجربة عند حسين. المواقيت المحسوبة بدقة دقيقة أو دقيقتين حسب الطريقة، ومع الإنترنت يصحح Mawaqit مواقيت Guyancourt.

## Version 1.6.0 — iPhone uniquement : contraste, une seule flèche, Athan Pro, arrière-plan, calendrier, lecteurs

Corrections iPhone seulement, d'après les captures de Hosit. Apple TV inchangée, sauf la liste des lecteurs partagée qui passe à 19.

- **Écriture visible en mode clair** : les listes التلاوة, الأذكار, الفهرس, المزيد et العلامات ne sont plus crème sur blanc. Lignes transparentes sur le fond vert, texte crème, textes secondaires crème atténué, barre de navigation foncée forcée sur iPhone (titre et flèche retour blancs sur vert, même en mode clair).
- **Une seule flèche retour dans les ahadith** : cause trouvée, avec 7 onglets iOS crée son onglet « Plus » système qui ajoute sa propre flèche. L'iPhone passe à 5 onglets : الرئيسية, المواقيت, القرآن, التلاوة, المزيد. الأحاديث, الأذكار, التقويم et الإعدادات sont dans المزيد, une seule NavigationStack, une seule flèche partout. Les accès rapides de l'Accueil ouvrent directement la bonne section.
- **Nom Athan Pro sous l'icône** : CFBundleDisplayName et CFBundleName « Athan Pro » écrits en clair dans un Info.plist explicite, produit renommé « Athan Pro.app », Bundle ID inchangé `com.hosit.adhanquran`. Le workflow GitHub vérifie le nom dans l'IPA fabriqué et échoue s'il manque. Si l'ancien nom reste après installation par-dessus l'ancienne application, iOS garde parfois l'ancien nom en cache : supprimer l'ancienne application puis installer la 1.6.0 (réglages et signets perdus dans ce cas), ou redémarrer l'iPhone.
- **Lecture en arrière-plan réparée** : mode audio déclaré en tableau dans Info.plist et vérifié par le workflow, session audio lecture longue durée, lecteur qui ne reste plus en attente de tampon, reprise après interruption (appel, Siri). التلاوة et bouton استماع du Coran continuent application en arrière-plan et écran verrouillé.
- **Lecteur écran verrouillé** : poster Athan Pro, titre sourate ou page, récitateur, position et durée, lecture, pause, suivant, précédent, déplacement dans le fichier. État réel du lecteur suivi en continu.
- **Calendrier hijri avec calendrier normal** : dans المزيد et accès rapide Accueil. Mois hijri Umm al-Qura en grille, jour hijri en grand et jour grégorien en petit dans chaque case, aujourd'hui en doré, mois précédent/suivant, bouton اليوم, fêtes islamiques marquées et listées (رأس السنة, عاشوراء, المولد, الإسراء والمعراج, رمضان, ليلة القدر تقريبًا, عيد الفطر, عرفة, عيد الأضحى). Les fêtes peuvent différer d'un jour selon l'observation du croissant. Français pour les menus seulement.
- **Flèches du Coran masquables** : un clic sur la page fait disparaître les flèches retour et suivant, un autre clic les ramène. Swipe, pincement et double toucher inchangés.
- **Couleur d'arrière-plan du Coran** : choix dans المزيد du Coran, beige clair par défaut, blanc, jaune clair, vert clair, bleu clair, rose clair, sombre. Choix sauvegardé, texte tajwid toujours lisible.
- **Tous les lecteurs** : 19 récitateurs au lieu de 10, noms arabes en entier dans التلاوة et المزيد du Coran, choix sauvegardé. Ajoutés : عبد الرحمن السديس, سعود الشريم, عبد الباسط مجود, الحصري مجود, هاني الرفاعي, محمد أيوب, إبراهيم الأخضر, أيمن سويد, شهريار برهيزكار. Audio de chaque lecteur vérifié réellement le 30 décembre 2026 sur le CDN (versets 1, 262, 6236 en HTTP 200) ; aucun lecteur sans audio dans la liste.

## الإصدار 1.6.0 — آيفون فقط: وضوح الكتابة، سهم واحد، Athan Pro، الخلفية، التقويم، المقرئون

إصلاحات للآيفون فقط حسب صور حسين. Apple TV لا تتغير، إلا قائمة المقرئين المشتركة أصبحت 19 مقرئًا.

- **الكتابة واضحة في الوضع الفاتح**: قوائم التلاوة والأذكار والفهرس والمزيد والعلامات لم تعد كريمية على أبيض. أسطر شفافة على الخلفية الخضراء ونص كريمي واضح، وشريط تنقل داكن في الآيفون.
- **سهم رجوع واحد في الأحاديث**: السبب أن iOS مع 7 تبويبات يصنع تبويب «المزيد» الخاص به ويضيف سهمه. الآيفون الآن 5 تبويبات: الرئيسية، المواقيت، القرآن، التلاوة، المزيد. والأحاديث والأذكار والتقويم والإعدادات داخل المزيد بسهم واحد.
- **اسم Athan Pro تحت الأيقونة**: مكتوب صراحة في Info.plist، ومعرّف التطبيق لا يتغير. إذا بقي الاسم القديم بعد التثبيت فوق القديم، احذف التطبيق القديم ثم ثبّت 1.6.0 أو أعد تشغيل الآيفون.
- **التلاوة في الخلفية**: وضع الصوت مكتوب صراحة ويتحقق منه GitHub، وجلسة صوت للتلاوة الطويلة، واستئناف بعد المكالمات. التلاوة وزر الاستماع يستمران والتطبيق في الخلفية والشاشة مقفلة.
- **مشغّل شاشة القفل**: صورة Athan Pro واسم السورة أو الصفحة والمقرئ والموضع والمدة وأزرار التشغيل والإيقاف والتالي والسابق.
- **التقويم الهجري مع الميلادي**: في المزيد، شهر هجري أم القرى، اليوم الهجري كبير والميلادي صغير، اليوم الحالي ذهبي، والمناسبات الإسلامية معلّمة ومذكورة، وقد تختلف بيوم حسب رؤية الهلال.
- **أسهم القرآن تختفي**: نقرة على الصفحة تخفي سهمي الرجوع والتالي، ونقرة أخرى تعيدهما.
- **لون خلفية القرآن**: اختيار في المزيد، بيج فاتح افتراضيًا، أبيض وأصفر وأخضر وأزرق ووردي فاتح وداكن، والاختيار محفوظ.
- **كل المقرئين**: 19 مقرئًا بدل 10، أسماء عربية كاملة، وصوت كل مقرئ تم التحقق منه فعليًا في 30 ديسمبر 2026.

## Version 1.5.2 — Apple TV uniquement : page du Coran, recherche, lecteurs

Corrections Apple TV seulement, à la télécommande. L'iPhone ne change pas.

- **Page du Coran qui défile pour lire les lignes** : la page beige est plus grande (environ 2 fois l'ancien affichage pleine hauteur) et découpée en 8 bandes focusables. Haut/bas de la télécommande descend bande par bande jusqu'en bas de la page, cadre doré sur la partie en cours, puis retour en haut. Le focus commence en haut de la page. Bas après la dernière bande atteint Lire/Signets/Défilement auto/Partager/Traduction/Hifz/Plus, haut avant la première atteint la barre Juz/Sourate, gauche/droite atteint les chevrons page précédente/suivante, boutons zoom toujours là.
- **Bouton pour valider la recherche** : vraie barre de recherche Apple TV avec bouton **بحث / Rechercher** focusable, bouton Effacer, validation aussi par Entrée du clavier. Les résultats s'affichent après validation. Partout : index des sourates du Coran, onglet Écoute, hadiths (3 lettres minimum, message affiché), adhkar. Ville/pays des Réglages : Entrée valide, bouton Mettre à jour les horaires déjà présent.
- **Liste déroulante des lecteurs** : dans l'onglet Écoute, bouton avec le nom du lecteur actuel en entier et flèche bas ; la liste s'ouvre dessous avec les 10 lecteurs, noms arabes en entier et lisibles, chaque nom focusable à la télécommande, coche sur le lecteur choisi, choix sauvegardé. Les muezzins des Réglages étaient déjà une liste de lignes complètes avec bouton Écouter, inchangée.

## الإصدار 1.5.2 — Apple TV فقط: صفحة القرآن والبحث والمقرئون

إصلاحات لApple TV فقط بالريموت. الآيفون لا يتغير.

- **صفحة القرآن تتحرك لقراءة الأسطر**: الصفحة البيج أكبر (نحو ضعف العرض السابق) ومقسمة إلى 8 أجزاء قابلة للتركيز. أعلى وأسفل في الريموت ينزل جزءًا بعد جزء حتى أسفل الصفحة مع إطار ذهبي، ثم العودة للأعلى. التركيز يبدأ أعلى الصفحة.
- **زر لتأكيد البحث**: شريط بحث حقيقي في Apple TV مع زر **بحث** قابل للتركيز وزر مسح، والتأكيد أيضًا بزر الإدخال. النتائج تظهر بعد التأكيد. في فهرس السور وتبويب التلاوة والأحاديث والأذكار.
- **قائمة منسدلة للمقرئين**: في تبويب التلاوة زر فيه اسم المقرئ الحالي كاملًا وسهم لأسفل، وتفتح القائمة تحته بالمقرئين العشرة، أسماء عربية كاملة وواضحة، كل اسم قابل للتركيز بالريموت، وعلامة على المختار، والاختيار محفوظ.

## Version 1.5.1 — Apple TV : télécommande et icône corrigées

- **Défilement à la télécommande réparé (Accueil et Horaires)** : sur Apple TV, un écran ne défile qu'en déplaçant le focus d'un élément focusable au suivant. La grande carte, l'en-tête, chaque ligne de prière, la ligne du vendredi et la carte hadith du jour sont maintenant focusables avec un anneau doré visible ; le focus de départ est sur la grande carte (Accueil) et le bouton adhan (Horaires). On peut descendre jusqu'en bas et remonter. Même vérification sur Hadiths et Réglages.
- **Icône Apple TV avec photo** : vraie icône tvOS en couches (brand assets « App Icon & Top Shelf Image ») : fond vert émeraude, arche dorée, مئذنة وهلال dorés, tailles 400×240 et 1280×768 en 1x et 2x, plus images Top Shelf 1920×720 et 2320×720. L'icône iPhone ne change pas.

## الإصدار 1.5.1 — Apple TV: إصلاح الريموت والأيقونة

- **إصلاح التمرير بالريموت (الرئيسية والمواقيت)**: على Apple TV لا تتحرك الشاشة إلا بنقل التركيز من عنصر قابل للتركيز إلى الذي بعده. البطاقة الكبيرة والعنوان وكل سطر صلاة وسطر الجمعة وبطاقة حديث اليوم أصبحت قابلة للتركيز بإطار ذهبي واضح، والتركيز يبدأ على البطاقة الكبيرة في الرئيسية وزر الأذان في المواقيت. يمكن النزول حتى الأسفل والصعود. نفس التحقق في الأحاديث والإعدادات.
- **أيقونة Apple TV بصورة**: أيقونة tvOS حقيقية بطبقات: خلفية خضراء زمردية وقوس ذهبي ومئذنة وهلال ذهبيان، بمقاسات 400×240 و1280×768، مع صور Top Shelf. أيقونة الآيفون لا تتغير.

## Version 1.5 — Athan Pro, lecture en arrière-plan, écran verrouillé

- **Nouveau nom : Athan Pro**, sur l'écran d'accueil iPhone et Apple TV et dans l'application. Le Bundle ID ne change pas : réglages, signets et dernière page sont gardés.
- **Lecture du Coran en arrière-plan sur iPhone** : onglet التلاوة / Écoute et bouton Lire du mushaf continuent application fermée et écran verrouillé (mode audio en arrière-plan).
- **Lecteur sur l'écran verrouillé** : poster vert émeraude et doré مئذنة وهلال avec « Athan Pro », titre de la sourate ou de la page, récitateur, position et durée, commandes lecture, pause, suivant, précédent et déplacement dans le fichier. Suivant/précédent changent de sourate dans l'onglet Écoute, de page dans le mushaf. En lecture verset par verset, position et durée sont celles du verset en cours.
- **Apple TV** : nom Athan Pro, lecture continue et télécommande préservées, mêmes commandes suivant/précédent.

## الإصدار 1.5 — Athan Pro، التلاوة في الخلفية وشاشة القفل

- **الاسم الجديد: Athan Pro** على شاشة الآيفون وApple TV وداخل التطبيق. معرّف التطبيق لا يتغير، فتبقى الإعدادات والعلامات وآخر صفحة.
- **تلاوة القرآن في الخلفية على الآيفون**: تبويب التلاوة وزر الاستماع في المصحف يستمران والتطبيق مغلق والشاشة مقفلة.
- **مشغّل على شاشة القفل**: صورة خضراء زمردية وذهبية فيها مئذنة وهلال واسم Athan Pro، اسم السورة أو الصفحة، المقرئ، الموضع والمدة، وأزرار تشغيل وإيقاف مؤقت والتالي والسابق والتنقل داخل الملف. التالي والسابق يغيّران السورة في تبويب التلاوة والصفحة في المصحف. عند التلاوة آية آية، الموضع والمدة للآية الجارية.
- **Apple TV**: اسم Athan Pro، والتلاوة والريموت كما هما، مع التالي والسابق.

## Version 1.4.1 — page du Coran en grand, fond beige

- **Écriture beaucoup plus grande** : les marges vides intégrées aux images de page sont recadrées automatiquement, la page occupe toute la largeur de l'iPhone, défilement vertical pour lire jusqu'en bas. Environ 40 % plus large qu'en 1.4.
- **Arrière-plan beige clair par défaut**, comme la photo de Hosit, pas blanc. Page sombre possible dans le menu Plus du Coran, fond de la page.
- **Zoom iPhone** : pincement avec les doigts, double toucher pour zoomer/dézoomer, déplacement dans la page zoomée. Glisser horizontal au zoom minimal pour tourner la page.
- **Apple TV** : page pleine hauteur, boutons zoom avant/arrière pilotables à la télécommande.

## الإصدار 1.4.1 — صفحة القرآن كبيرة وخلفية بيج

- **الكتابة أكبر بكثير**: تُقصّ الهوامش الفارغة داخل صور الصفحات تلقائيًا، والصفحة تأخذ عرض الآيفون كاملًا مع تمرير عمودي للقراءة حتى الأسفل. أكبر بنحو 40٪ من الإصدار 1.4.
- **الخلفية بيج فاتح افتراضيًا** كما في صورة حسين، وليست بيضاء. الصفحة الداكنة ممكنة من قائمة المزيد في القرآن.
- **التكبير على الآيفون**: بالقرص بالأصابع، ولمس مرتين للتكبير والتصغير، والتحرك داخل الصفحة المكبرة. السحب الأفقي عند الحجم العادي لقلب الصفحة.
- **Apple TV**: الصفحة بكامل الارتفاع، وأزرار تكبير وتصغير بالريموت.

## Version 1.4 — nouveautés

- **Interface comme la photo choisie** : fond vert émeraude très foncé et doré dès l'ouverture, même si le téléphone est en mode clair ; mosquée, coupoles, minarets et croissant dorés ; grande carte crème avec date hijri, prochaine prière et compte à rebours en 3 boîtes ; lignes de prière vert foncé bord doré, iqama en pastille, prochaine prière surlignée doré. Choix des thèmes et mode clair/sombre toujours dans les Réglages ; français pour les menus seulement.
- **Coran comme un mushaf** : 604 pages du mushaf Madani en tajwid coloré (images KFGQPC V4 via jsDelivr, miroir GitHub en repli), page/Juz/sourate en haut, navigation par page, sourate et juz, signets, reprise à la dernière page, boutons Lire, Signets, Défilement automatique, Partager, Traduction française (Muhammad Hamidullah, quran.com), Hifz (voile ligne par ligne), Plus. Connexion internet nécessaire, pas de hors-ligne complet.
- **Onglet التلاوة / Écoute à part** : 10 récitateurs, 114 sourates, lecture/pause, précédent/suivant, enchaînement automatique. Fichier sourate unique pour 3 récitateurs, verset par verset pour les 7 autres selon le CDN.
- **Notification avec le son de l'adhan sur iPhone** : début de l'adhan du muezzin choisi, environ 28 secondes (limite iOS 30 secondes), même application fermée ; choix adhan ou son système dans les Réglages. Rappel et iqama en son système. Adhan complet quand l'application est ouverte. Les 13 muezzins sont inclus.
- **Apple TV pilotable à la télécommande** : focus visible doré et agrandi partout, listes et boutons focusables, Coran page par page aux chevrons focusables (focus de départ sur page suivante), feuilles avec bouton Fermer, retour Menu du système, grand texte. Notifications iPhone seulement, limite tvOS.

## الإصدار 1.4 — الجديد

- **الواجهة كما في الصورة المختارة**: خلفية خضراء زمردية داكنة وذهبية من أول فتح، حتى لو كان الهاتف في الوضع الفاتح؛ مسجد وقباب ومآذن وهلال ذهبية؛ بطاقة كريمية كبيرة فيها التاريخ الهجري والصلاة القادمة وعدّ تنازلي في 3 خانات؛ أسطر مواقيت خضراء داكنة بإطار ذهبي والإقامة في كبسولة والصلاة القادمة مميزة بالذهبي. اختيار المظهر والوضع الفاتح/الداكن في الإعدادات، والفرنسية للقوائم فقط.
- **القرآن كمصحف**: 604 صفحات من المصحف المدني بالتجويد الملون (صور KFGQPC V4 عبر jsDelivr مع مرآة GitHub)، الصفحة والجزء والسورة في الأعلى، تنقل بالصفحة والسورة والجزء، علامات، عودة لآخر صفحة، أزرار الاستماع والعلامات والتمرير التلقائي والمشاركة والترجمة الفرنسية والحفظ والمزيد. يلزم اتصال إنترنت.
- **تبويب التلاوة منفصل**: 10 مقرئين و114 سورة، تشغيل/إيقاف مؤقت، السابق/التالي، انتقال تلقائي للسورة التالية.
- **إشعار بصوت الأذان على الآيفون**: بداية أذان المؤذن المختار نحو 28 ثانية (حد iOS هو 30 ثانية) حتى والتطبيق مغلق، مع اختيار الأذان أو صوت النظام في الإعدادات. الأذان الكامل عند فتح التطبيق. المؤذنون الـ13 كلهم موجودون.
- **Apple TV بالريموت**: تركيز ذهبي واضح وكبير في كل مكان، قوائم وأزرار قابلة للتركيز، صفحات القرآن بأزرار تركيز، إغلاق النوافذ بزر الإغلاق أو Menu، نص كبير. الإشعارات للآيفون فقط، حدّ نظام tvOS.


## ماذا يحتوي التطبيق؟

- **مواقيت الصلاة**: افتراضيًا **مواقيت مسجد Guyancourt UMG كما في Mawaqit** (الأذان والإقامة وصلاة الجمعة)، تُقرأ من صفحة المسجد العامة على Mawaqit وتُحفظ لليوم. على Apple TV، وعلى الآيفون إن تعذرت القراءة، تُحسب المواقيت حسب إعدادات مسجد Guyancourt في Mawaqit كما لوحظت في 30 ديسمبر 2026: الفجر -4 دقائق، الظهر +5، المغرب +3 عن حساب فرنسا UOIF، العشاء ثابتة 19:30 في الشتاء (نوفمبر إلى فبراير)، الإقامة بعد الأذان بـ7 دقائق للفجر و5 دقائق لغيره، الجمعة 12:20 و13:15. مكتوب في التطبيق أنها حسب إعدادات المسجد، وليست قراءة مباشرة. يمكنك اختيار مدينة أخرى في العالم وطريقة الحساب، أو زر «استخدام موقعي».
- **الأذان**: زر تشغيل يدوي، وشاشة أذان كاملة مع الصوت تلقائيًا عند دخول الوقت **أثناء فتح التطبيق** أو عند فتحه من إشعار. **إشعارات محلية** للصلوات الخمس القادمة باسم الصلاة ووقتها ومسجد Guyancourt UMG.
- **اختيار المؤذن**: 13 صوت أذان لمؤذنين معروفين ومساجد مشهورة، مع زر «سماع» تجريبي لكل مؤذن في الإعدادات. يُحفظ اختيارك في الجهاز ويُستعمل في الأذان اليدوي والتلقائي وشاشة الأذان الكاملة (انظر قسم «اختيار المؤذن» أدناه).
- **القرآن الكريم**: السور الـ114 كاملة مع الآيات بالعربية من AlQuran Cloud API العامة (api.alquran.cloud)، بحث بالاسم أو الرقم.
- **التلاوة الصوتية**: اختيار المقرئ (مشاري العفاسي، عبد الباسط، الحصري، المنشاوي، ماهر المعيقلي، الشاطري، عبد الله بصفر، الحذيفي، العجمي، محمد جبريل)، تلاوة سورة كاملة أو آية واحدة.
- **الأحاديث النبوية**: **صحيح البخاري كاملًا (7277 حديثًا، 97 كتابًا) وصحيح مسلم كاملًا (7459 حديثًا، 57 كتابًا)** أولًا، ثم أبو داود والترمذي والنسائي وابن ماجه وموطأ مالك والدارمي ورياض الصالحين وغيرها: 17 كتابًا و50884 حديثًا. تنقل بالكتاب، بحث بالعربية داخل الكتاب المفتوح، مرجع دقيق لكل حديث. تُجلب عند أول فتح ثم تُحفظ في الجهاز. تنبيه صادق: مسند أحمد غير كامل في هذا المصدر (1374 حديثًا فقط).
- **الأذكار**: **حصن المسلم كاملًا: 133 فئة و302 ذكرًا** مع عدد التكرار والمرجع لكل ذكر، عداد وشريط تقدم وبحث، مدمج في التطبيق ويعمل دون إنترنت.
- **الواجهة**: أخضر زمردي وذهبي، قبة وهلال، بطاقات كريمية، زخارف إسلامية خفيفة، عربي RTL، خط كبير على Apple TV وتنقل بالريموت. أيقونة التطبيق: مئذنة وهلال ذهبيان على أخضر.
- **تبويب الإعدادات**: إشعارات لكل صلاة على حدة، تذكير قبل الأذان (5 أو 10 أو 15 أو 30 دقيقة)، إشعار عند الإقامة، **الوضع الفاتح / الوضع الداكن / تلقائي حسب الجهاز**، حجم النص، اختيار المؤذن، المدينة وطريقة الحساب، ومواقيت مسجد Guyancourt. تُحفظ كل اختياراتك وتُطبق فورًا.

لا مفاتيح API، لا حسابات، لا تتبع. يحتاج التطبيق اتصال إنترنت للمواقيت والقرآن والتلاوة والأذان.

## كيف تفتح المشروع وتشغّله (على Mac)

1. فك ضغط ملف zip.
2. افتح ملف **AdhanQuran.xcodeproj** بالنقر المزدوج (يلزم Xcode 15 أو أحدث من Mac App Store، مجانًا).
3. في Xcode، اختر المشروع من القائمة اليسرى، ثم تبويب **Signing & Capabilities**:
   - فعّل **Automatically manage signing**.
   - اختر **Team**: حساب Apple ID الخاص بك (أضفه من Xcode ← Settings ← Accounts إن لم يكن موجودًا). الحساب المجاني يكفي للتشغيل على أجهزتك.
   - إن ظهر خطأ في Bundle Identifier، غيّره لأي اسم فريد مثل `com.اسمك.adhanquran`.
4. **التشغيل على iPhone**: وصّل الآيفون بالكابل (أو Wi-Fi)، اختره من قائمة الأجهزة أعلى Xcode، ثم اضغط زر التشغيل ▶. أول مرة: على الآيفون اذهب إلى الإعدادات ← عام ← VPN وإدارة الجهاز، ووثّق شهادة المطور الخاصة بك.
5. **التشغيل على Apple TV**: في Apple TV اذهب إلى الإعدادات ← الريموت والأجهزة ← تطبيق Remote والبلوتوث، واترك الشاشة مفتوحة. في Xcode اذهب إلى Window ← Devices and Simulators، اختر Apple TV من الشبكة وأدخل الرمز الظاهر على التلفاز. بعدها اختر Apple TV من قائمة الأجهزة واضغط ▶.
6. يمكنك أيضًا التشغيل على المحاكي (Simulator) لآيفون أو Apple TV بدون أي جهاز.

ملاحظة: بحساب Apple ID المجاني، التطبيق المثبت على جهازك يتوقف بعد **7 أيام** ويحتاج إعادة تشغيل من Xcode. حساب مطور Apple المدفوع (99 دولار/سنة) يجعل المدة سنة كاملة ويسمح بالنشر على App Store.

## كيف تصنع ملف IPA؟

ملف IPA لا يُصنع إلا بتوقيع حسابك على Mac:

1. اختر وجهة **Any iOS Device (arm64)** من قائمة الأجهزة أعلى Xcode.
2. من القائمة: **Product ← Archive**.
3. عند انتهاء الأرشفة تفتح نافذة Organizer: اختر الأرشيف ثم **Distribute App**.
4. اختر **Custom** ثم **Development** (للتثبيت على أجهزتك المسجلة) أو **Ad Hoc**، وتابع الخطوات ووقّع بحسابك.
5. سيُحفظ ملف **.ipa** في المجلد الذي تختاره.

لـ Apple TV لا يوجد IPA بالمعنى نفسه؛ التثبيت يكون مباشرة من Xcode على الجهاز أو عبر TestFlight بحساب مطور مدفوع.

## بنية المشروع

```
AdhanQuran.xcodeproj/     ملف المشروع (target واحد متعدد المنصات iOS + tvOS)
AdhanQuran/
  AdhanQuranApp.swift     نقطة البداية، عربي RTL
  ContentView.swift       التبويبات والألوان والخطوط
  PrayerView.swift        شاشة المواقيت والأذان
  SettingsView.swift      تبويب الإعدادات: إشعارات، مظهر فاتح/داكن، مؤذن، مدينة
  NotificationManager.swift إشعارات محلية مجدولة لأوقات الصلاة
  AdhanFullScreenView.swift شاشة الأذان الكاملة
  PrayerService.swift     Aladhan API + الموقع
  QuranView.swift         قائمة السور وشاشة السورة والتلاوة
  QuranService.swift      AlQuran Cloud API
  AudioPlayerManager.swift تشغيل الأذان والتلاوة
  HadithView.swift        الأحاديث وحديث اليوم
  AdhkarView.swift        الأذكار مع العداد
  LocalData.swift         بيانات الأحاديث والأذكار المحلية
  Models.swift            النماذج وقائمة المقرئين وطرق الحساب
  Assets.xcassets/        الأيقونة ولون التمييز
```

## حدود صادقة

- هذا المشروع كُتب بدون Mac، فلم يُبنَ ولم يُختبر فعليًا في Xcode. البنية قياسية (SwiftUI، target متعدد المنصات) لكن قد تظهر أخطاء صغيرة عند أول بناء تحتاج إصلاحًا بسيطًا.
- أيقونة التطبيق فارغة (أماكن محجوزة بدون صور)؛ أضف صورك في Assets.xcassets ← AppIcon إن أردت، أو اتركها وسيستخدم النظام أيقونة افتراضية عند التشغيل على جهازك. للنشر على App Store الأيقونة إلزامية.
- الأذان التلقائي بصوت كامل يعمل أثناء فتح التطبيق فقط. عند إغلاقه تصلك إشعارات محلية مجدولة للصلوات الخمس القادمة؛ وعلى Apple TV لا يستطيع أي تطبيق أن يفتح نفسه فوق فيلم أو تطبيق آخر (انظر قسم «الأذان على Apple TV» أعلاه).
- أصوات الأذان والتلاوة تُبث من خوادم Islamic Network / AlAdhan العامة؛ تحتاج إنترنت، وحقوق التسجيلات لأصحابها.

## الأذان على Apple TV — ما يمكن وما لا يمكن

**بصراحة: Apple TV لا يسمح لأي تطبيق أن يفتح نفسه تلقائيًا فوق فيلم أو تطبيق آخر، ولا أن يشغّل صوت الأذان في الخلفية عند دخول وقت الصلاة.** هذا منع من نظام tvOS نفسه، وينطبق على كل التطبيقات، ولا توجد طريقة قانونية لتجاوزه.

ما يفعله هذا التطبيق بدلًا من ذلك:

- **إشعارات محلية مجدولة** لأوقات الصلاة الخمسة القادمة (على الآيفون فقط، نظام tvOS لا يسمح بها على Apple TV)، باسم الصلاة ووقتها ومسجد Guyancourt UMG. تُحدَّث الجدولة كلما حُدّثت المواقيت أو فُتح التطبيق. عند أول تشغيل يطلب التطبيق إذن الإشعارات؛ فعّله.
- **عند فتح التطبيق من الإشعار**: تظهر شاشة أذان كاملة ويبدأ صوت الأذان تلقائيًا.
- **إذا بقي التطبيق مفتوحًا على التلفاز** عند دخول الوقت: تظهر شاشة الأذان الكاملة ويُشغَّل الصوت تلقائيًا دون لمس شيء.
- صوت الإشعار نفسه هو صوت النظام الافتراضي، لأن صوت أذان مخصص داخل الإشعار يجب أن يكون ملفًا داخل التطبيق وأقصر من 30 ثانية. الأذان الكامل يُسمع عند فتح التطبيق.

بدائل عملية لسماع الأذان في البيت:

1. **اترك التطبيق مفتوحًا على Apple TV** على شاشة المواقيت، فينطلق الأذان وحده عند كل وقت.
2. **إشعارات الآيفون**: ثبّت التطبيق على iPhone أيضًا وفعّل الإشعارات، فيصلك التنبيه حتى لو كنت تشاهد فيلمًا على التلفاز.
3. **HomePod**: أنشئ أتمتة في تطبيق المنزل (Home) تشغّل صوتًا أو قائمة تشغيل فيها الأذان في أوقات تقريبية، وحدّثها كل فترة لأن المواقيت تتغير.
4. **أتمتة HomeKit**: مصباح أو مكبر صوت متوافق يعمل عند وقت الصلاة كتنبيه بصري أو صوتي.

## L'adhan sur Apple TV — ce qui est possible et ce qui ne l'est pas

**En toute honnêteté : Apple TV ne permet à aucune application de se lancer toute seule par-dessus un film ou une autre application, ni de jouer l'adhan en arrière-plan à l'heure de la prière.** C'est une limite du système tvOS lui-même, valable pour toutes les applications, sans contournement légal.

Ce que fait cette application à la place :

- **Notifications locales programmées** pour les cinq prochaines prières (sur iPhone et Apple TV si le système les affiche), avec le nom de la prière, son heure et la mosquée Guyancourt UMG. La programmation est mise à jour à chaque actualisation des horaires et à chaque ouverture. Autorisez les notifications au premier lancement.
- **En ouvrant l'application depuis la notification** : l'écran d'adhan plein écran s'affiche et le son démarre automatiquement.
- **Si l'application reste ouverte sur la TV** à l'heure de la prière : l'écran d'adhan plein écran apparaît et le son démarre tout seul, sans rien toucher.
- Le son de la notification elle-même est le son par défaut du système : un son d'adhan personnalisé dans une notification doit être un fichier intégré à l'application, de moins de 30 secondes. L'adhan complet s'entend à l'ouverture de l'application.

Alternatives pratiques pour entendre l'adhan à la maison :

1. **Laissez l'application ouverte sur l'Apple TV** sur l'écran des horaires : l'adhan part tout seul à chaque prière.
2. **Notifications iPhone** : installez aussi l'application sur l'iPhone et activez les notifications ; vous serez prévenu même pendant un film sur la TV.
3. **HomePod** : créez une automatisation dans l'app Maison qui lance un son ou une playlist contenant l'adhan à des heures approximatives, à ajuster régulièrement car les horaires changent.
4. **Automatisation HomeKit** : une lampe ou une enceinte compatible qui s'active à l'heure de la prière, en signal visuel ou sonore.

## اختيار المؤذن

في تبويب **الإعدادات ← اختيار المؤذن**، تجد قائمة بأصوات أذان مؤذنين معروفين. اضغط اسم المؤذن لاختياره (تظهر علامة ✓)، واضغط زر **«سماع»** بجانبه لتشغيل أذانه تجريبيًا قبل الاختيار، و«إيقاف» لإيقافه. يُحفظ اختيارك في الجهاز (UserDefaults) ويُستعمل تلقائيًا في:

- زر «تشغيل الأذان» اليدوي،
- الأذان التلقائي عند دخول الوقت أثناء فتح التطبيق،
- شاشة الأذان الكاملة عند فتح التطبيق من إشعار، ويظهر فيها اسم المؤذن المختار.

المؤذنون المتوفرون (13):

| المؤذن | المصدر |
|---|---|
| مشاري راشد العفاسي | AlAdhan (cdn.aladhan.com) |
| أحمد النفيس | AlAdhan |
| حافظ مصطفى أوزجان — تركيا | AlAdhan |
| مشاري راشد العفاسي — قناة دبي | AlAdhan |
| مشاري راشد العفاسي — تسجيل آخر | AlAdhan |
| منصور الزهراني | AlAdhan |
| أذان الحرم المكي 1 | Internet Archive (مجموعة adhan_201709) |
| أذان الحرم المكي 2 | Internet Archive |
| أذان المدينة المنورة | Internet Archive |
| ناصر القطامي | Internet Archive |
| محمد رفعت | Internet Archive |
| أذان المسجد الأقصى | Internet Archive |
| عبد المجيد السريحي | Internet Archive |

ملاحظات بصراحة:

- الأصوات تُبث من الإنترنت عند التشغيل، فهي تحتاج اتصالًا؛ لا توجد ملفات أذان داخل التطبيق.
- تحققنا من كل الروابط في 30 ديسمبر 2026 (ردّت بنجاح كملفات صوت MP3)، لكن بقاءها متاحة بيد أصحاب الخوادم (Islamic Network / AlAdhan وInternet Archive)، وحقوق التسجيلات لأصحابها. الاستعمال الشخصي هو المقصود؛ للنشر التجاري راجع حقوق كل تسجيل.
- صوت الإشعار نفسه يبقى صوت النظام الافتراضي؛ صوت المؤذن المختار يُسمع عند فتح التطبيق (يدويًا أو من الإشعار أو وهو مفتوح)، لأن صوت إشعار مخصص يجب أن يكون ملفًا داخل التطبيق وأقصر من 30 ثانية.

## Choisir le muezzin

Dans l'onglet **Réglages ← Choisir le muezzin** (اختيار المؤذن), vous trouverez une liste d'adhans de muezzins connus. Touchez le nom d'un muezzin pour le choisir (une coche ✓ apparaît), et le bouton **« سماع » (Écouter)** à côté de son nom pour entendre son adhan en aperçu avant de choisir ; « إيقاف » arrête l'écoute. Votre choix est enregistré sur l'appareil (UserDefaults) et utilisé automatiquement pour :

- le bouton manuel « تشغيل الأذان » (Lancer l'adhan),
- l'adhan automatique à l'heure de la prière quand l'application est ouverte,
- l'écran d'adhan plein écran à l'ouverture depuis une notification, où le nom du muezzin choisi s'affiche.

Muezzins disponibles (13) : Mishary Rashid Alafasy (trois enregistrements, dont celui de la chaîne Dubaï One TV), Ahmad al-Nafees, Hafiz Mustafa Özcan (Turquie) et Mansour Al-Zahrani, depuis le CDN AlAdhan / Islamic Network (cdn.aladhan.com) ; adhan du Haram de La Mecque (deux enregistrements), adhan de Médine, Nasser Al-Qatami, Mohamed Refat, adhan de la mosquée Al-Aqsa et Abdul Majid Al-Surehi, depuis la collection publique Internet Archive « adhan_201709 » (archive.org/details/adhan_201709).

En toute honnêteté :

- Les sons sont diffusés depuis Internet à la lecture : une connexion est nécessaire, aucun fichier d'adhan n'est intégré à l'application.
- Tous les liens ont été vérifiés le 30 décembre 2026 (réponse réussie, fichiers audio MP3), mais leur disponibilité dépend des hébergeurs (Islamic Network / AlAdhan et Internet Archive), et les droits des enregistrements appartiennent à leurs propriétaires. Usage personnel prévu ; pour une publication commerciale, vérifiez les droits de chaque enregistrement.
- Le son de la notification elle-même reste le son par défaut du système ; la voix du muezzin choisi s'entend à l'ouverture de l'application (manuellement, depuis la notification, ou si elle est déjà ouverte), car un son de notification personnalisé doit être un fichier intégré à l'application, de moins de 30 secondes.


## Correction version 1.3.2 — compilation Apple TV (suite)

- Correction de la compilation tvOS (GitHub Actions run #22, job Apple TV en erreur, le job iPhone avait réussi) : le masquage du fond des listes (`scrollContentBackground`), le style de champ bordé arrondi et le style de sélecteur segmented, qui n'existent pas sur Apple TV, sont maintenant réservés à iPhone ; sur Apple TV, listes, champs ville/pays et choix de langue utilisent les styles système de tvOS.
- **Notifications : iPhone seulement.** tvOS ne donne pas accès au contenu des notifications (titre, texte, son) : tout le code de notifications est réservé à iOS et ne fait rien sur Apple TV. Sur la télé, laisse l'application ouverte : l'écran d'adhan complet s'affiche et l'adhan sonne à l'heure de la prière. C'est aussi écrit dans l'onglet Réglages.
- Audit complet du projet pour Apple TV : audio, localisation, lecture Mawaqit, recherche, listes, boutons, onglets, mode clair/sombre et taille du texte vérifiés ; tout ce qui est propre à iPhone est conditionné.
- Aucun changement de comportement sur iPhone : mêmes écrans, mêmes notifications, mêmes réglages.

## إصلاح النسخة 1.3.2 — بناء Apple TV (تتمة)

- إصلاح بناء tvOS: إخفاء خلفية القوائم ونمط حقل النص المحدود ونمط المحدد المجزأ أصبحت للآيفون فقط، وعلى Apple TV تُستعمل أنماط نظام tvOS.
- **الإشعارات للآيفون فقط**: نظام tvOS لا يسمح بمحتوى الإشعارات، فكل كود الإشعارات للآيفون ولا يعمل على Apple TV. على التلفاز اترك التطبيق مفتوحًا، فتظهر شاشة الأذان كاملة ويُسمع الأذان عند دخول الوقت.
- مراجعة كاملة للمشروع من أجل Apple TV، ولا تغيير في سلوك الآيفون.

## Correction version 1.3.1 — compilation Apple TV

- Correction de la compilation tvOS (GitHub Actions, job Apple TV en erreur) : la session audio `AVAudioSession` et ses réglages, qui n'existent que sur iPhone, sont maintenant réservés à iOS. Sur Apple TV, la lecture de l'adhan et de la récitation se fait avec le lecteur audio du système, sans session audio à régler.
- L'autorisation de localisation sur Apple TV ne demande que « pendant l'utilisation », la seule que tvOS connaît.
- Aucun changement sur iPhone : mêmes écrans, mêmes réglages, même son.

## إصلاح النسخة 1.3.1 — بناء Apple TV

- إصلاح بناء tvOS: إعدادات جلسة الصوت الخاصة بالآيفون أصبحت للآيفون فقط. على Apple TV يعمل صوت الأذان والتلاوة بمشغل النظام مباشرة.
- إذن الموقع على Apple TV يطلب «أثناء الاستخدام» فقط، وهو الوحيد المعروف في tvOS.
- لا تغيير على الآيفون: نفس الشاشات والإعدادات والصوت.

## Nouveautés version 1.3 — page d'accueil et langue français/arabe

- **Onglet Accueil / الرئيسية** en premier en bas de l'écran, sur iPhone et Apple TV : nom de l'application, date hijri et date grégorienne, mosquée Guyancourt, prochaine prière avec compte à rebours et iqama, horaires du jour en résumé avec le vendredi, accès rapides (Coran et récitations, hadiths, adhkar, réglages), et hadith du jour.
- **Choix de la langue de l'interface** dans l'onglet Réglages : **العربية ou Français**, sauvegardé et appliqué tout de suite à toute l'interface (onglets, titres, boutons, réglages, notifications, sens de lecture droite-gauche ou gauche-droite).
- **Le français concerne uniquement les menus et les textes de l'interface.** Tout le contenu religieux reste en arabe : le Coran, les hadiths, les adhkar, les noms des sourates et des livres de hadiths dans le contenu.
- **Choix du thème** dans l'onglet Réglages, avec aperçu visuel de chaque thème : **vert émeraude et doré** (actuel), **bleu nuit et doré**, **crème clair**, **noir et doré**. Choix sauvegardé, appliqué tout de suite à toute l'application, compatible mode clair et mode sombre, sur iPhone et Apple TV.

## جديد النسخة 1.3 — الصفحة الرئيسية ولغة الواجهة

- **تبويب الرئيسية** أول تبويب أسفل الشاشة، على الآيفون وApple TV: اسم التطبيق، التاريخ الهجري والميلادي، مسجد Guyancourt، الصلاة القادمة مع العد التنازلي والإقامة، مواقيت اليوم مختصرة مع صلاة الجمعة، وصول سريع إلى الأقسام (القرآن والتلاوة، الأحاديث، الأذكار، الإعدادات)، وحديث اليوم.
- **اختيار لغة الواجهة** في تبويب الإعدادات: **العربية أو Français**، يُحفظ ويُطبق فورًا على الواجهة كلها (التبويبات، العناوين، الأزرار، الإعدادات، الإشعارات، واتجاه القراءة).
- **الفرنسية للقوائم ونصوص الواجهة فقط.** كل المحتوى الديني يبقى بالعربية: القرآن والأحاديث والأذكار وأسماء السور وكتب الحديث في المحتوى.
- **اختيار المظهر** في تبويب الإعدادات، مع معاينة بصرية لكل مظهر: **أخضر زمردي وذهبي** (الحالي)، **أزرق ليلي وذهبي**، **كريمي فاتح**، **أسود وذهبي**. يُحفظ الاختيار ويُطبق فورًا على التطبيق كله، مع الوضع الفاتح والداكن، على الآيفون وApple TV.

## Nouveautés version 1.2 — onglet Réglages

Un nouvel onglet **الإعدادات (Réglages)** en bas de l'écran, sur iPhone et Apple TV :

- **Notifications** : activer ou couper les notifications de prière, choisir prière par prière (الفجر، الظهر، العصر، المغرب، العشاء), rappel avant l'adhan (sans, 5, 10, 15 ou 30 minutes), notification à l'iqama, et adhan automatique quand l'application est ouverte. Chaque changement reprogramme les notifications tout de suite, pour aujourd'hui et demain.
- **Affichage** : **mode clair, mode sombre, ou automatique selon l'appareil**. Clair : fond crème, texte vert foncé. Sombre : fond vert émeraude, texte crème. Doré et vert assortis dans les deux modes, dans toute l'application.
- **Taille du texte** : petit, normal, grand, très grand (sur Apple TV, le texte reste grand et fixe pour la télécommande).
- **Regroupés dans cet onglet** : choix du muezzin avec écoute, ville et méthode de calcul, bouton « استخدام موقعي », horaires de la mosquée Guyancourt comme sur Mawaqit avec lien et retour rapide à Guyancourt.
- Tous les choix sont sauvegardés sur l'appareil et appliqués immédiatement.

## جديد النسخة 1.2 — تبويب الإعدادات

تبويب جديد **الإعدادات** أسفل الشاشة، على الآيفون وApple TV:

- **الإشعارات**: تفعيل أو إيقاف إشعارات الصلاة، اختيار كل صلاة وحدها (الفجر، الظهر، العصر، المغرب، العشاء)، تذكير قبل الأذان (بدون، 5 أو 10 أو 15 أو 30 دقيقة)، إشعار عند الإقامة، والأذان التلقائي أثناء فتح التطبيق. كل تغيير يعيد جدولة الإشعارات فورًا لليوم والغد.
- **العرض**: **الوضع الفاتح، الوضع الداكن، أو تلقائي حسب الجهاز**. الفاتح: خلفية كريمية ونص أخضر غامق. الداكن: خلفية خضراء زمردية ونص كريمي. في التطبيق كله.
- **حجم النص**: صغير، عادي، كبير، كبير جدًا (على Apple TV يبقى النص كبيرًا ثابتًا للريموت).
- **مجموعة في هذا التبويب**: اختيار المؤذن مع السماع، المدينة وطريقة الحساب، زر «استخدام موقعي»، ومواقيت مسجد Guyancourt كما في Mawaqit مع الرابط والعودة السريعة إلى Guyancourt.
- تُحفظ كل اختياراتك في الجهاز وتُطبق فورًا.

## Nouveautés version 1.1

- **Horaires Mawaqit Guyancourt** : par défaut, les horaires exacts de la mosquée Guyancourt UMG comme sur Mawaqit (adhan, iqama, vendredi), lus sur la page publique de la mosquée et gardés pour la journée. Sur Apple TV, et sur iPhone si la lecture échoue, les horaires sont calculés selon les réglages de la mosquée Guyancourt sur Mawaqit, observés le 30 décembre 2026 : Fajr -4 min, Dhuhr +5, Maghrib +3 par rapport au calcul France UOIF, Isha fixe 19:30 en hiver (novembre à février), iqama 7 min après Fajr et 5 min après les autres, vendredi 12:20 et 13:15. L'application écrit que ce sont les réglages de la mosquée, pas une lecture directe.
- **Adhkar complets** : حصن المسلم entier, 133 catégories et 302 adhkar, répétitions et référence, dans l'application, hors ligne.
- **Hadiths** : صحيح البخاري complet (7 277 hadiths, 97 livres) et صحيح مسلم complet (7 459 hadiths, 57 livres) en premier, puis 15 autres collections, 50 884 hadiths au total. Navigation par livre, recherche en arabe dans le livre ouvert, référence précise. Téléchargé au premier accès puis gardé sur l'appareil. مسند أحمد est incomplet dans cette source (1 374 hadiths).
- **Icône** : minaret et croissant dorés sur vert émeraude, iPhone et Apple TV.
- **Interface** : vert émeraude foncé et doré, coupole et croissant, cartes crème, ornements islamiques légers.

## Fabriquer l'IPA gratuitement sur GitHub (sans Mac)

Tu n'as pas de Mac ? GitHub peut fabriquer le fichier IPA pour toi, gratuitement, sur un Mac de GitHub. Le fichier prêt à l'emploi est déjà dans le projet : `.github/workflows/build-ipa.yml`. Il fabrique deux fichiers : `AdhanQuran.ipa` pour iPhone et `AdhanQuran-tvOS.ipa` pour Apple TV. Ces IPA ne sont pas signés : c'est Signulous (ou ton compte Apple) qui les signera ensuite.

### Pas à pas, doucement

1. **Crée un compte GitHub gratuit** : va sur github.com, bouton « Sign up », mets ton e-mail et un mot de passe. C'est gratuit.
2. **Crée un dépôt** (un dossier en ligne) : bouton vert « New repository ». Nom par exemple `adhan-quran`. Laisse « Public » ou choisis « Private », les deux marchent. Clique « Create repository ».
3. **Envoie les fichiers du projet** : décompresse le fichier zip du projet sur ton ordinateur. Sur la page du dépôt, clique « uploading an existing file », puis glisse **tout le contenu** du dossier du projet : `AdhanQuran.xcodeproj`, le dossier `AdhanQuran`, `README.md` et le dossier `.github`. Attention : le dossier `.github` est très important, c'est lui qui contient la recette de fabrication. Sur certains ordinateurs, les dossiers qui commencent par un point sont cachés : affiche les fichiers cachés pour le voir. Clique ensuite « Commit changes ».
4. **Lance la fabrication** : en haut du dépôt, clique l'onglet « Actions ». Si GitHub demande d'activer les workflows, clique le bouton vert pour les activer. À gauche, clique « Build IPA », puis à droite le bouton « Run workflow », puis encore « Run workflow » en vert.
5. **Attends** : la fabrication prend quelques minutes. Un rond jaune qui tourne = en cours. Une coche verte = réussi. Une croix rouge = erreur (voir plus bas).
6. **Télécharge l'IPA** : clique sur la fabrication terminée (la ligne avec la coche verte). En bas de la page, section « Artifacts », télécharge `AdhanQuran-iOS-IPA` pour iPhone et `AdhanQuran-tvOS-IPA` pour Apple TV. GitHub te donne un fichier zip : décompresse-le, dedans il y a le fichier `.ipa`.
7. **Donne l'IPA à Signulous** : envoie le fichier `.ipa` dans ton compte Signulous comme ils l'expliquent, puis installe l'application sur ton iPhone ou ton Apple TV depuis Signulous.

### Avertissements honnêtes

- **Signulous peut s'arrêter d'un coup** : Signulous utilise des certificats d'entreprise. Apple peut révoquer le certificat à tout moment, et l'application arrête de marcher jusqu'à ce que Signulous en donne un nouveau. C'est le risque connu de ce genre de service payant.
- **Ne donne jamais ton mot de passe Apple** à Signulous ni à personne. Ils n'en ont pas besoin pour signer ton IPA.
- **Ce build n'a pas été testé sur un Mac ici** : le projet a été préparé sans Xcode. Au premier lancement sur GitHub, il peut y avoir des erreurs de compilation.
- **Si tu vois une croix rouge** : clique sur la fabrication en erreur, puis sur l'étape en rouge, copie tout le journal d'erreur (le texte, surtout les lignes avec « error: ») et envoie-le-moi dans la conversation. Je corrigerai le projet et je te renverrai les fichiers corrigés.

## صنع ملف IPA مجانًا على GitHub (بدون Mac)

ليس عندك Mac؟ يستطيع GitHub صنع ملف IPA لك مجانًا على جهاز Mac تابع له. الملف الجاهز موجود أصلًا في المشروع: `.github/workflows/build-ipa.yml`. وهو يصنع ملفين: `AdhanQuran.ipa` للآيفون و`AdhanQuran-tvOS.ipa` لجهاز Apple TV. هذان الملفان غير موقّعين: Signulous (أو حساب Apple الخاص بك) هو من سيوقّعهما بعد ذلك.

### خطوة بخطوة، على مهل

1. **أنشئ حساب GitHub مجانيًا**: اذهب إلى github.com واضغط «Sign up» وضع بريدك وكلمة سر. الحساب مجاني.
2. **أنشئ مستودعًا** (مجلدًا على الإنترنت): الزر الأخضر «New repository». سمّه مثلًا `adhan-quran`. اترك «Public» أو اختر «Private»، كلاهما يعمل. اضغط «Create repository».
3. **أرسل ملفات المشروع**: فك ضغط ملف zip الخاص بالمشروع على حاسوبك. في صفحة المستودع اضغط «uploading an existing file» ثم اسحب **كل محتويات** مجلد المشروع: `AdhanQuran.xcodeproj` ومجلد `AdhanQuran` و`README.md` ومجلد `.github`. انتبه: مجلد `.github` مهم جدًا، ففيه وصفة الصنع. في بعض الحواسيب تكون المجلدات التي تبدأ بنقطة مخفية: أظهر الملفات المخفية لتراه. ثم اضغط «Commit changes».
4. **شغّل الصنع**: في أعلى المستودع اضغط تبويب «Actions». إذا طلب GitHub تفعيل workflows فاضغط الزر الأخضر لتفعيلها. على اليسار اضغط «Build IPA»، ثم على اليمين زر «Run workflow»، ثم «Run workflow» الأخضر مرة أخرى.
5. **انتظر**: الصنع يأخذ بضع دقائق. دائرة صفراء تدور = جارٍ العمل. علامة صح خضراء = نجح. علامة × حمراء = خطأ (انظر الأسفل).
6. **نزّل ملف IPA**: اضغط على عملية الصنع المنتهية (السطر ذو العلامة الخضراء). في أسفل الصفحة، قسم «Artifacts»، نزّل `AdhanQuran-iOS-IPA` للآيفون و`AdhanQuran-tvOS-IPA` لجهاز Apple TV. يعطيك GitHub ملف zip: فك ضغطه، وبداخله ملف `.ipa`.
7. **أعطِ ملف IPA إلى Signulous**: أرسل ملف `.ipa` إلى حسابك في Signulous كما يشرحون، ثم ثبّت التطبيق على آيفونك أو Apple TV من Signulous.

### تحذيرات بصراحة

- **قد يتوقف Signulous فجأة**: يستعمل Signulous شهادات شركات. تستطيع Apple إلغاء الشهادة في أي وقت، فيتوقف التطبيق عن العمل حتى يعطيك Signulous شهادة جديدة. هذا هو الخطر المعروف لهذا النوع من الخدمات المدفوعة.
- **لا تعطِ كلمة سر Apple الخاصة بك أبدًا** إلى Signulous ولا إلى أي أحد. هم لا يحتاجونها لتوقيع ملف IPA.
- **لم يُختبر هذا البناء على Mac هنا**: أُعدّ المشروع بدون Xcode. عند أول تشغيل على GitHub قد تظهر أخطاء تجميع.
- **إذا رأيت علامة × حمراء**: اضغط على عملية الصنع الخاطئة، ثم على الخطوة الحمراء، وانسخ سجل الخطأ كاملًا (النص، خصوصًا الأسطر التي فيها «error:») وأرسله لي في المحادثة. سأصلح المشروع وأعيد إليك الملفات المصححة.
