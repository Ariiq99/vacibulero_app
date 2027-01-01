import '../models/study_word.dart';

class ExploreTheme {
  final String name;
  final String emoji;
  final List<List<StudyWord>> levels; // index 0..2 = Level 1..3
  const ExploreTheme(this.name, this.emoji, this.levels);
}

const levelNames = ['Level 1 · Foundations', 'Level 2 · Intermediate', 'Level 3 · Advanced'];
const levelHints = [
  'Build confidence with everyday words.',
  'Express your ideas with more precision.',
  'Explore nuance and richer vocabulary.',
];

StudyWord _w(String w, String pos, String id, String ex, String exId, {String ipa = ''}) =>
    StudyWord(word: w, pos: pos, meaningId: id, ipa: ipa, example: ex, exampleId: exId);

/// 3 words per set for now (PB-05 grows this to 12 per set).
final exploreThemes = <ExploreTheme>[
  ExploreTheme('Daily conversation', '💬', [
    [
      _w('adaptable', 'adjective', 'mudah beradaptasi', 'She is adaptable when plans change.', 'Dia mudah beradaptasi saat rencana berubah.', ipa: '/əˈdæp.tə.bəl/'),
      _w('grateful', 'adjective', 'bersyukur', 'I’m grateful for your help today.', 'Aku bersyukur atas bantuanmu hari ini.', ipa: '/ˈɡreɪt.fəl/'),
      _w('convenient', 'adjective', 'praktis, nyaman', 'The café is convenient for a quick chat.', 'Kafe itu praktis untuk mengobrol sebentar.', ipa: '/kənˈviː.ni.ənt/'),
    ],
    [
      _w('reassure', 'verb', 'menenangkan', 'A kind note can reassure a nervous friend.', 'Catatan yang ramah bisa menenangkan teman yang gugup.', ipa: '/ˌriː.əˈʃʊr/'),
      _w('spontaneous', 'adjective', 'spontan', 'We took a spontaneous trip to the coast.', 'Kami melakukan perjalanan spontan ke pantai.', ipa: '/spɑːnˈteɪ.ni.əs/'),
      _w('hesitate', 'verb', 'ragu-ragu', 'Don’t hesitate to ask if you’re lost.', 'Jangan ragu bertanya jika kamu tersesat.', ipa: '/ˈhez.ə.teɪt/'),
    ],
    [
      _w('nostalgic', 'adjective', 'bernostalgia', 'The old song made him nostalgic.', 'Lagu lama itu membuatnya bernostalgia.', ipa: '/nɑːˈstæl.dʒɪk/'),
      _w('wholehearted', 'adjective', 'sepenuh hati', 'She gave a wholehearted apology.', 'Dia meminta maaf dengan sepenuh hati.', ipa: '/ˌhoʊlˈhɑːr.t̬ɪd/'),
      _w('serendipity', 'noun', 'kebetulan yang menyenangkan', 'Finding that little bookshop was pure serendipity.', 'Menemukan toko buku kecil itu benar-benar kebetulan yang menyenangkan.', ipa: '/ˌser.ənˈdɪp.ə.t̬i/'),
    ],
  ]),
  ExploreTheme('Academic / TOEFL', '🎓', [
    [
      _w('analyze', 'verb', 'menganalisis', 'Students analyze the data in groups.', 'Para siswa menganalisis data secara berkelompok.', ipa: '/ˈæn.əl.aɪz/'),
      _w('evidence', 'noun', 'bukti', 'The essay needs more evidence.', 'Esai itu butuh lebih banyak bukti.', ipa: '/ˈev.ə.dəns/'),
      _w('significant', 'adjective', 'penting, signifikan', 'There was a significant increase in scores.', 'Ada peningkatan nilai yang signifikan.', ipa: '/sɪɡˈnɪf.ɪ.kənt/'),
    ],
    [
      _w('hypothesis', 'noun', 'hipotesis', 'The team tested their hypothesis twice.', 'Tim menguji hipotesis mereka dua kali.', ipa: '/haɪˈpɑː.θə.sɪs/'),
      _w('contrast', 'verb', 'membandingkan perbedaan', 'The author will contrast two views of education.', 'Penulis akan membandingkan perbedaan dua pandangan tentang pendidikan.', ipa: '/kənˈtræst/'),
      _w('derive', 'verb', 'memperoleh, menurunkan', 'We derive meaning from context.', 'Kita memperoleh makna dari konteks.', ipa: '/dɪˈraɪv/'),
    ],
    [
      _w('ambiguous', 'adjective', 'taksa, ambigu', 'The question was ambiguous.', 'Pertanyaannya taksa.', ipa: '/æmˈbɪɡ.ju.əs/'),
      _w('substantiate', 'verb', 'menguatkan dengan bukti', 'You must substantiate your claim.', 'Kamu harus menguatkan klaimmu dengan bukti.', ipa: '/səbˈstæn.ʃi.eɪt/'),
      _w('discrepancy', 'noun', 'ketidaksesuaian', 'There is a discrepancy in the report.', 'Ada ketidaksesuaian dalam laporan itu.', ipa: '/dɪˈskrep.ən.si/'),
    ],
  ]),
  ExploreTheme('Business', '💼', [
    [
      _w('deadline', 'noun', 'tenggat waktu', 'The deadline is Friday.', 'Tenggat waktunya hari Jumat.', ipa: '/ˈded.laɪn/'),
      _w('schedule', 'verb', 'menjadwalkan', 'Let’s schedule a call next week.', 'Mari jadwalkan telepon minggu depan.', ipa: '/ˈskedʒ.uːl/'),
      _w('budget', 'noun', 'anggaran', 'We have a small budget this quarter.', 'Kita punya anggaran kecil kuartal ini.', ipa: '/ˈbʌdʒ.ɪt/'),
    ],
    [
      _w('negotiate', 'verb', 'bernegosiasi', 'They negotiate prices every month.', 'Mereka menegosiasikan harga setiap bulan.', ipa: '/nəˈɡoʊ.ʃi.eɪt/'),
      _w('stakeholder', 'noun', 'pemangku kepentingan', 'Every stakeholder joined the meeting.', 'Setiap pemangku kepentingan hadir dalam rapat.', ipa: '/ˈsteɪkˌhoʊl.dɚ/'),
      _w('revenue', 'noun', 'pendapatan', 'Revenue grew by ten percent.', 'Pendapatan tumbuh sepuluh persen.', ipa: '/ˈrev.ə.nuː/'),
    ],
    [
      _w('leverage', 'verb', 'memanfaatkan', 'We can leverage our local network.', 'Kita bisa memanfaatkan jaringan lokal kita.', ipa: '/ˈlev.ɚ.ɪdʒ/'),
      _w('scalable', 'adjective', 'dapat dikembangkan', 'The product must be scalable.', 'Produk itu harus dapat dikembangkan.', ipa: '/ˈskeɪ.lə.bəl/'),
      _w('mitigate', 'verb', 'mengurangi (risiko)', 'We mitigate risk with a clear plan.', 'Kami mengurangi risiko dengan rencana yang jelas.', ipa: '/ˈmɪt̬.ə.ɡeɪt/'),
    ],
  ]),
];
