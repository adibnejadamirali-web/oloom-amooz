// ============================================================================
// OloomAmooz Admin Panel — Separate Web Management Dashboard
// Connects securely via Supabase Auth + RLS-enforced admin_roles table.
// ============================================================================

let sb = null;
let currentAdminRole = null;
let activeTab = "overview";

const $ = (id) => document.getElementById(id);

function initConfigFields() {
  const cfg = window.OLOOM_CONFIG || {};
  $("cfgUrl").value = localStorage.getItem("oloom_sb_url") || cfg.SUPABASE_URL || "";
  $("cfgKey").value = localStorage.getItem("oloom_sb_key") || cfg.SUPABASE_ANON_KEY || "";
}

function showMsg(el, text, isErr = false) {
  el.textContent = text;
  el.classList.remove("hidden", "err", "ok");
  el.classList.add(isErr ? "err" : "ok");
  if (!isErr) setTimeout(() => el.classList.add("hidden"), 4000);
}

function toast(text, isErr = false) {
  showMsg($("globalToast"), text, isErr);
}

function gradeOptions() {
  const labels = ["", "کلاس اول", "کلاس دوم", "کلاس سوم", "کلاس چهارم", "کلاس پنجم", "کلاس ششم", "کلاس هفتم", "کلاس هشتم", "کلاس نهم"];
  return labels.slice(1).map((l, i) => `<option value="${i + 1}">${l}</option>`).join("");
}

function esc(s) {
  return String(s ?? "").replace(/[&<>"']/g, (m) => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;"
  }[m]));
}

async function handleLogin() {
  const url = $("cfgUrl").value.trim();
  const key = $("cfgKey").value.trim();
  const email = $("loginEmail").value.trim();
  const password = $("loginPassword").value;

  if (!url.startsWith("https://") || key.length < 20) {
    return showMsg($("loginMsg"), "آدرس یا کلید عمومی Supabase نامعتبر است.", true);
  }
  if (!email || !password) {
    return showMsg($("loginMsg"), "ایمیل و رمز عبور مدیر را وارد کنید.", true);
  }

  localStorage.setItem("oloom_sb_url", url);
  localStorage.setItem("oloom_sb_key", key);
  sb = window.supabase.createClient(url, key);

  const { data, error } = await sb.auth.signInWithPassword({ email, password });
  if (error || !data.user) {
    return showMsg($("loginMsg"), error?.message || "ورود ناموفق بود.", true);
  }

  const { data: roleRow, error: roleErr } = await sb
    .from("admin_roles")
    .select("role")
    .eq("user_id", data.user.id)
    .maybeSingle();

  if (roleErr || !roleRow) {
    await sb.auth.signOut();
    return showMsg($("loginMsg"), "دسترسی رد شد: این حساب در جدول admin_roles مجوز مدیریت ندارد.", true);
  }

  currentAdminRole = roleRow.role;
  $("adminRoleLabel").textContent = `نقش: ${currentAdminRole}`;
  $("loginView").classList.add("hidden");
  $("dashboardView").classList.remove("hidden");
  renderTab("overview");
}

async function handleLogout() {
  if (sb) await sb.auth.signOut();
  $("dashboardView").classList.add("hidden");
  $("loginView").classList.remove("hidden");
}

async function renderTab(tab) {
  activeTab = tab;
  document.querySelectorAll(".nav-btn").forEach((b) => {
    b.classList.toggle("active", b.dataset.tab === tab);
  });

  const root = $("tabContent");
  root.innerHTML = `<div class="card">در حال بارگذاری...</div>`;

  if (tab === "overview") return renderOverview(root);
  if (tab === "books") return renderBooks(root);
  if (tab === "chapters") return renderChapters(root);
  if (tab === "videos") return renderVideos(root);
  if (tab === "quizzes") return renderQuizzes(root);
  if (tab === "resources") return renderResources(root);
  if (tab === "moderation") return renderModeration(root);
  if (tab === "users") return renderUsers(root);
  if (tab === "notifications") return renderNotifications(root);
}

// 1. OVERVIEW
async function renderOverview(root) {
  const [users, books, chapters, quizzes, pendingPosts, reports] = await Promise.all([
    sb.from("profiles").select("id", { count: "exact", head: true }),
    sb.from("science_books").select("id", { count: "exact", head: true }),
    sb.from("chapters").select("id", { count: "exact", head: true }),
    sb.from("quizzes").select("id", { count: "exact", head: true }),
    sb.from("community_posts").select("id", { count: "exact", head: true }).eq("moderation_status", "pending"),
    sb.from("community_reports").select("id", { count: "exact", head: true }).eq("status", "open"),
  ]);

  root.innerHTML = `
    <h1>داشبورد مدیریت علوم‌آموز</h1>
    <p>نمای کلی آمار، محتوای منتشرشده و صف بررسی انجمن.</p>
    <div class="stats-grid">
      <div class="card"><div class="stat-value">${users.count ?? 0}</div><div>دانش‌آموزان</div></div>
      <div class="card"><div class="stat-value">${books.count ?? 0}</div><div>کتاب‌های PDF</div></div>
      <div class="card"><div class="stat-value">${chapters.count ?? 0}</div><div>فصل‌ها</div></div>
      <div class="card"><div class="stat-value">${quizzes.count ?? 0}</div><div>آزمون‌ها</div></div>
      <div class="card"><div class="stat-value" style="color:var(--warning)">${pendingPosts.count ?? 0}</div><div>پست‌های در انتظار تأیید</div></div>
      <div class="card"><div class="stat-value" style="color:var(--danger)">${reports.count ?? 0}</div><div>گزارش‌های باز</div></div>
    </div>
    <div class="card">
      <h3>یادآوری مهم مجوز محتوا</h3>
      <p>فقط فایل‌های کتاب درسی، فیلم‌ها و مدل‌های سه‌بعدی دارای مجوز رسمی را بارگذاری کنید. تمام تغییرات از طریق RLS فقط با دسترسی <code>admin_roles</code> مجاز هستند.</p>
    </div>
  `;
}

// 2. BOOKS & PDF UPLOAD
async function renderBooks(root) {
  const { data: rows } = await sb.from("science_books").select("*").order("grade_id");
  root.innerHTML = `
    <h1>مدیریت کتاب‌های علوم (PDF)</h1>
    <div class="card">
      <h3>افزودن / بارگذاری کتاب جدید</h3>
      <div class="grid-2">
        <div class="field"><label>پایه تحصیلی</label><select id="bkGrade">${gradeOptions()}</select></div>
        <div class="field"><label>عنوان کتاب</label><input id="bkTitle" placeholder="مثلاً: علوم تجربی هفتم" /></div>
        <div class="field"><label>سال تحصیلی</label><input id="bkYear" placeholder="1405-1406" /></div>
        <div class="field"><label>نسخه</label><input id="bkVersion" value="1.0" /></div>
        <div class="field"><label>توضیح مجوز / ناشر</label><input id="bkLicense" placeholder="منبع قانونی و دارای مجوز" /></div>
        <div class="field"><label>فایل PDF (یا آدرس مستقیم)</label><input id="bkFile" type="file" accept="application/pdf" /></div>
      </div>
      <div class="field"><label>آدرس مستقیم PDF (اگر فایل آپلود نمی‌کنید)</label><input id="bkUrl" placeholder="https://..." /></div>
      <button id="saveBookBtn">ذخیره و انتشار کتاب</button>
    </div>
    <div class="card table-wrap">
      <h3>کتاب‌های ثبت‌شده</h3>
      <table>
        <thead><tr><th>پایه</th><th>عنوان</th><th>نسخه</th><th>وضعیت</th><th>عملیات</th></tr></thead>
        <tbody>
          ${(rows || []).map((b) => `
            <tr>
              <td>کلاس ${b.grade_id}</td>
              <td>${esc(b.title_fa)}</td>
              <td>${esc(b.version)}</td>
              <td><span class="badge ${b.is_published ? "approved" : "pending"}">${b.is_published ? "منتشرشده" : "پیش‌نویس"}</span></td>
              <td><button class="danger" onclick="deleteRow('science_books','${b.id}','books')">حذف</button></td>
            </tr>`).join("")}
        </tbody>
      </table>
    </div>
  `;

  $("saveBookBtn").onclick = async () => {
    const grade_id = Number($("bkGrade").value);
    const title_fa = $("bkTitle").value.trim();
    if (!title_fa) return toast("عنوان کتاب الزامی است.", true);

    let pdf_public_url = $("bkUrl").value.trim() || null;
    let pdf_storage_path = null;
    let file_size_bytes = 0;

    const file = $("bkFile").files[0];
    if (file) {
      pdf_storage_path = `grade_${grade_id}/${Date.now()}_${file.name}`;
      const up = await sb.storage.from("textbooks-pdf").upload(pdf_storage_path, file, { upsert: true });
      if (up.error) return toast("خطا در آپلود PDF: " + up.error.message, true);
      const { data: pub } = sb.storage.from("textbooks-pdf").getPublicUrl(pdf_storage_path);
      pdf_public_url = pub.publicUrl;
      file_size_bytes = file.size;
    }

    const { error } = await sb.from("science_books").insert({
      grade_id,
      title_fa,
      academic_year: $("bkYear").value.trim(),
      version: $("bkVersion").value.trim() || "1.0",
      license_note: $("bkLicense").value.trim(),
      pdf_public_url,
      pdf_storage_path,
      file_size_bytes,
      is_published: true,
    });
    if (error) return toast(error.message, true);
    toast("کتاب با موفقیت ذخیره شد.");
    renderTab("books");
  };
}

// 3. CHAPTERS & BOOKLETS
async function renderChapters(root) {
  const { data: rows } = await sb.from("chapters").select("*").order("grade_id").order("chapter_number");
  root.innerHTML = `
    <h1>مدیریت فصل‌ها و جزوه‌ها</h1>
    <div class="card">
      <h3>افزودن فصل جدید</h3>
      <div class="grid-2">
        <div class="field"><label>پایه تحصیلی</label><select id="chGrade">${gradeOptions()}</select></div>
        <div class="field"><label>شماره فصل</label><input id="chNum" type="number" min="1" value="1" /></div>
        <div class="field"><label>عنوان فصل</label><input id="chTitle" placeholder="عنوان رسمی فصل" /></div>
        <div class="field"><label>صفحه شروع PDF</label><input id="chPage" type="number" min="1" /></div>
      </div>
      <div class="field"><label>خلاصه فصل</label><textarea id="chSummary"></textarea></div>
      <div class="field"><label>آموزش کامل درس (Markdown)</label><textarea id="chLesson"></textarea></div>
      <div class="field"><label>جزوه: خلاصه درس</label><textarea id="chBookletSummary"></textarea></div>
      <div class="field"><label>جزوه: نکات مهم امتحانی</label><textarea id="chExamTips"></textarea></div>
      <div class="field"><label>جزوه: جمع‌بندی فصل</label><textarea id="chRecap"></textarea></div>
      <button id="saveChapterBtn">ذخیره و انتشار فصل</button>
    </div>
    <div class="card table-wrap">
      <table>
        <thead><tr><th>پایه</th><th>فصل</th><th>عنوان</th><th>عملیات</th></tr></thead>
        <tbody>
          ${(rows || []).map((c) => `
            <tr>
              <td>کلاس ${c.grade_id}</td>
              <td>${c.chapter_number}</td>
              <td>${esc(c.title_fa)}</td>
              <td><button class="danger" onclick="deleteRow('chapters','${c.id}','chapters')">حذف</button></td>
            </tr>`).join("")}
        </tbody>
      </table>
    </div>
  `;

  $("saveChapterBtn").onclick = async () => {
    const title_fa = $("chTitle").value.trim();
    if (!title_fa) return toast("عنوان فصل الزامی است.", true);
    const { error } = await sb.from("chapters").insert({
      grade_id: Number($("chGrade").value),
      chapter_number: Number($("chNum").value || 1),
      title_fa,
      start_page: $("chPage").value ? Number($("chPage").value) : null,
      summary_fa: $("chSummary").value.trim(),
      lesson_body_md: $("chLesson").value.trim(),
      booklet_summary_md: $("chBookletSummary").value.trim(),
      booklet_exam_tips_md: $("chExamTips").value.trim(),
      booklet_recap_md: $("chRecap").value.trim(),
      is_published: true,
    });
    if (error) return toast(error.message, true);
    toast("فصل با موفقیت اضافه شد.");
    renderTab("chapters");
  };
}

// 4. VIDEOS
async function renderVideos(root) {
  const [{ data: chapters }, { data: videos }] = await Promise.all([
    sb.from("chapters").select("id,grade_id,title_fa").order("grade_id"),
    sb.from("chapter_videos").select("*").order("created_at", { ascending: false }),
  ]);

  root.innerHTML = `
    <h1>مدیریت فیلم‌های آموزشی</h1>
    <div class="card">
      <div class="grid-2">
        <div class="field"><label>پایه</label><select id="vdGrade">${gradeOptions()}</select></div>
        <div class="field"><label>فصل مرتبط</label>
          <select id="vdChapter">
            ${(chapters || []).map((c) => `<option value="${c.id}">[کلاس ${c.grade_id}] ${esc(c.title_fa)}</option>`).join("")}
          </select>
        </div>
        <div class="field"><label>عنوان ویدئو</label><input id="vdTitle" /></div>
        <div class="field"><label>مدت زمان (ثانیه)</label><input id="vdDur" type="number" value="300" /></div>
      </div>
      <div class="field"><label>آدرس ویدئو (MP4/HLS دارای مجوز)</label><input id="vdUrl" placeholder="https://..." /></div>
      <button id="saveVideoBtn">افزودن ویدئو</button>
    </div>
    <div class="card table-wrap">
      <table>
        <thead><tr><th>عنوان</th><th>پایه</th><th>مدت</th><th>عملیات</th></tr></thead>
        <tbody>
          ${(videos || []).map((v) => `
            <tr>
              <td>${esc(v.title_fa)}</td>
              <td>کلاس ${v.grade_id}</td>
              <td>${Math.round((v.duration_seconds || 0) / 60)} دقیقه</td>
              <td><button class="danger" onclick="deleteRow('chapter_videos','${v.id}','videos')">حذف</button></td>
            </tr>`).join("")}
        </tbody>
      </table>
    </div>
  `;

  $("saveVideoBtn").onclick = async () => {
    const { error } = await sb.from("chapter_videos").insert({
      grade_id: Number($("vdGrade").value),
      chapter_id: $("vdChapter").value,
      title_fa: $("vdTitle").value.trim(),
      video_url: $("vdUrl").value.trim(),
      duration_seconds: Number($("vdDur").value || 0),
      is_published: true,
    });
    if (error) return toast(error.message, true);
    toast("ویدئو ذخیره شد.");
    renderTab("videos");
  };
}

// 5. QUIZZES
async function renderQuizzes(root) {
  const { data: quizzes } = await sb.from("quizzes").select("*").order("created_at", { ascending: false });
  root.innerHTML = `
    <h1>مدیریت آزمون‌ها</h1>
    <div class="card">
      <div class="grid-2">
        <div class="field"><label>پایه</label><select id="qzGrade">${gradeOptions()}</select></div>
        <div class="field"><label>عنوان آزمون</label><input id="qzTitle" /></div>
        <div class="field"><label>نوع</label>
          <select id="qzType"><option value="mcq">تستی</option><option value="descriptive">تشریحی</option><option value="mixed">ترکیبی</option></select>
        </div>
        <div class="field"><label>پاداش XP</label><input id="qzXp" type="number" value="40" /></div>
      </div>
      <div class="field"><label>سؤال اول</label><input id="qzPrompt" placeholder="صورت سؤال" /></div>
      <div class="field"><label>گزینه‌ها (با کاما انگلیسی جدا کنید)</label><input id="qzOpts" placeholder="گزینه1,گزینه2,گزینه3,گزینه4" /></div>
      <div class="field"><label>شماره گزینه صحیح (شروع از 0)</label><input id="qzCorrect" type="number" min="0" max="3" value="0" /></div>
      <button id="saveQuizBtn">ساخت آزمون</button>
    </div>
    <div class="card table-wrap">
      <table>
        <thead><tr><th>عنوان</th><th>پایه</th><th>نوع</th><th>XP</th><th>عملیات</th></tr></thead>
        <tbody>
          ${(quizzes || []).map((q) => `
            <tr>
              <td>${esc(q.title_fa)}</td>
              <td>کلاس ${q.grade_id}</td>
              <td>${esc(q.quiz_type)}</td>
              <td>${q.xp_reward}</td>
              <td><button class="danger" onclick="deleteRow('quizzes','${q.id}','quizzes')">حذف</button></td>
            </tr>`).join("")}
        </tbody>
      </table>
    </div>
  `;

  $("saveQuizBtn").onclick = async () => {
    const title_fa = $("qzTitle").value.trim();
    const { data: qRow, error } = await sb.from("quizzes").insert({
      grade_id: Number($("qzGrade").value),
      title_fa,
      quiz_type: $("qzType").value,
      xp_reward: Number($("qzXp").value || 40),
      is_published: true,
    }).select().single();
    if (error) return toast(error.message, true);

    const prompt_fa = $("qzPrompt").value.trim();
    if (prompt_fa) {
      await sb.from("quiz_questions").insert({
        quiz_id: qRow.id,
        question_type: $("qzType").value === "descriptive" ? "descriptive" : "mcq",
        prompt_fa,
        options_json: $("qzOpts").value.split(",").map((s) => s.trim()).filter(Boolean),
        correct_index: Number($("qzCorrect").value || 0),
      });
    }
    toast("آزمون ساخته شد.");
    renderTab("quizzes");
  };
}

// 6. GAMES / 3D / VIRTUAL LAB / WEBSITES
async function renderResources(root) {
  const [{ data: models }, { data: sites }] = await Promise.all([
    sb.from("models_3d").select("*"),
    sb.from("recommended_websites").select("*"),
  ]);
  root.innerHTML = `
    <h1>مدل‌های سه‌بعدی، بازی، آزمایشگاه و وب‌سایت‌ها</h1>
    <div class="card">
      <h3>افزودن مدل سه‌بعدی (.glb)</h3>
      <div class="grid-2">
        <div class="field"><label>پایه</label><select id="m3Grade">${gradeOptions()}</select></div>
        <div class="field"><label>عنوان</label><input id="m3Title" /></div>
        <div class="field"><label>آدرس GLB</label><input id="m3Url" placeholder="https://.../model.glb" /></div>
        <div class="field"><label>توضیحات</label><input id="m3Desc" /></div>
      </div>
      <button id="save3dBtn">افزودن مدل سه‌بعدی</button>
    </div>
    <div class="card">
      <h3>افزودن وب‌سایت علمی پیشنهادی</h3>
      <div class="grid-2">
        <div class="field"><label>عنوان</label><input id="wsTitle" /></div>
        <div class="field"><label>آدرس HTTPS</label><input id="wsUrl" placeholder="https://..." /></div>
      </div>
      <button id="saveSiteBtn">افزودن وب‌سایت</button>
    </div>
    <div class="card table-wrap">
      <h3>مدل‌های سه‌بعدی (${(models || []).length}) • وب‌سایت‌ها (${(sites || []).length})</h3>
      <table>
        <thead><tr><th>نوع</th><th>عنوان</th><th>عملیات</th></tr></thead>
        <tbody>
          ${(models || []).map((m) => `<tr><td>3D</td><td>${esc(m.title_fa)}</td><td><button class="danger" onclick="deleteRow('models_3d','${m.id}','resources')">حذف</button></td></tr>`).join("")}
          ${(sites || []).map((s) => `<tr><td>Web</td><td>${esc(s.title_fa)}</td><td><button class="danger" onclick="deleteRow('recommended_websites','${s.id}','resources')">حذف</button></td></tr>`).join("")}
        </tbody>
      </table>
    </div>
  `;

  $("save3dBtn").onclick = async () => {
    const { error } = await sb.from("models_3d").insert({
      grade_id: Number($("m3Grade").value),
      title_fa: $("m3Title").value.trim(),
      glb_url: $("m3Url").value.trim(),
      description_fa: $("m3Desc").value.trim(),
      is_published: true,
    });
    if (error) return toast(error.message, true);
    toast("مدل سه‌بعدی ثبت شد.");
    renderTab("resources");
  };

  $("saveSiteBtn").onclick = async () => {
    const { error } = await sb.from("recommended_websites").insert({
      title_fa: $("wsTitle").value.trim(),
      url: $("wsUrl").value.trim(),
    });
    if (error) return toast(error.message, true);
    toast("وب‌سایت علمی اضافه شد.");
    renderTab("resources");
  };
}

// 7. MODERATION QUEUE & REPORTS
async function renderModeration(root) {
  const [{ data: posts }, { data: reports }] = await Promise.all([
    sb.from("community_posts").select("*").order("created_at", { ascending: false }).limit(50),
    sb.from("community_reports").select("*").order("created_at", { ascending: false }).limit(50),
  ]);

  root.innerHTML = `
    <h1>نظارت و تأیید محتوای انجمن</h1>
    <div class="card table-wrap">
      <h3>مطالب کاربران</h3>
      <table>
        <thead><tr><th>نویسنده</th><th>پایه</th><th>عنوان</th><th>وضعیت</th><th>عملیات</th></tr></thead>
        <tbody>
          ${(posts || []).map((p) => `
            <tr>
              <td>${esc(p.author_name)}</td>
              <td>${p.grade_id}</td>
              <td>${esc(p.title)}</td>
              <td><span class="badge ${p.moderation_status}">${esc(p.moderation_status)}</span></td>
              <td style="display:flex;gap:6px;">
                <button class="success" onclick="moderatePost('${p.id}','approved')">تأیید</button>
                <button class="danger" onclick="moderatePost('${p.id}','rejected')">رد</button>
              </td>
            </tr>`).join("")}
        </tbody>
      </table>
    </div>
    <div class="card table-wrap">
      <h3>گزارش‌های تخلف (${(reports || []).length})</h3>
      <table>
        <thead><tr><th>دلیل</th><th>وضعیت</th><th>پست</th></tr></thead>
        <tbody>
          ${(reports || []).map((r) => `<tr><td>${esc(r.reason)}</td><td>${esc(r.status)}</td><td>${esc(r.post_id)}</td></tr>`).join("")}
        </tbody>
      </table>
    </div>
  `;
}

// 8. USERS
async function renderUsers(root) {
  const { data: users } = await sb.from("profiles").select("id,full_name,grade_id,xp_total,level,is_suspended").order("created_at", { ascending: false }).limit(100);
  root.innerHTML = `
    <h1>مدیریت کاربران</h1>
    <div class="card table-wrap">
      <table>
        <thead><tr><th>نام</th><th>پایه</th><th>سطح / XP</th><th>وضعیت</th></tr></thead>
        <tbody>
          ${(users || []).map((u) => `
            <tr>
              <td>${esc(u.full_name || "بدون نام")}</td>
              <td>کلاس ${u.grade_id}</td>
              <td>L${u.level} / ${u.xp_total} XP</td>
              <td>${u.is_suspended ? "مسدود" : "فعال"}</td>
            </tr>`).join("")}
        </tbody>
      </table>
    </div>
  `;
}

// 9. NOTIFICATIONS
async function renderNotifications(root) {
  root.innerHTML = `
    <h1>ارسال اعلان به دانش‌آموزان</h1>
    <div class="card">
      <div class="field"><label>پایه هدف (خالی = همه پایه‌ها)</label>
        <select id="ntGrade"><option value="">همه پایه‌ها</option>${gradeOptions()}</select>
      </div>
      <div class="field"><label>عنوان اعلان</label><input id="ntTitle" /></div>
      <div class="field"><label>متن پیام</label><textarea id="ntBody"></textarea></div>
      <button id="sendNotifBtn">ارسال اعلان</button>
    </div>
  `;
  $("sendNotifBtn").onclick = async () => {
    const g = $("ntGrade").value;
    const { error } = await sb.from("notifications").insert({
      target_grade_id: g ? Number(g) : null,
      title_fa: $("ntTitle").value.trim(),
      body_fa: $("ntBody").value.trim(),
    });
    if (error) return toast(error.message, true);
    toast("اعلان ثبت و ارسال شد.");
    $("ntTitle").value = "";
    $("ntBody").value = "";
  };
}

window.deleteRow = async (table, id, reloadTab) => {
  if (!confirm("آیا از حذف این مورد مطمئن هستید؟")) return;
  const { error } = await sb.from(table).delete().eq("id", id);
  if (error) return toast(error.message, true);
  toast("حذف انجام شد.");
  renderTab(reloadTab);
};

window.moderatePost = async (postId, status) => {
  const { error } = await sb.from("community_posts").update({ moderation_status: status }).eq("id", postId);
  if (error) return toast(error.message, true);
  toast(`وضعیت پست به ${status} تغییر کرد.`);
  renderTab("moderation");
};

document.addEventListener("DOMContentLoaded", () => {
  initConfigFields();
  $("loginBtn").onclick = handleLogin;
  $("logoutBtn").onclick = handleLogout;
  document.querySelectorAll(".nav-btn").forEach((b) => {
    b.onclick = () => renderTab(b.dataset.tab);
  });
});
