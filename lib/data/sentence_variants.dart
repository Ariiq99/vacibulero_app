import '../models/sentence_pair.dart';

/// Extra example sentences per word (3 each) so every review shows a
/// different sentence. Reviews use them in order, never repeating a sentence
/// until all of them have been used.
const kSentenceVariants = <String, List<SentencePair>>{
  'adapt': [
    SentencePair('Animals adapt to the cold in different ways.', 'Hewan menyesuaikan diri dengan dingin dengan cara berbeda.'),
    SentencePair('New students adapt quickly when friends help them.', 'Siswa baru cepat menyesuaikan diri saat teman membantu.'),
    SentencePair('You can adapt this recipe if you have no eggs.', 'Kamu bisa menyesuaikan resep ini kalau tidak punya telur.'),
  ],
  'endeavor': [
    SentencePair('Every new endeavor starts with a small step.', 'Setiap usaha baru dimulai dari langkah kecil.'),
    SentencePair('Her latest endeavor is a small bakery.', 'Usaha terbarunya adalah sebuah toko roti kecil.'),
    SentencePair('We wish you luck in this endeavor.', 'Kami mendoakan kesuksesanmu dalam upaya ini.'),
  ],
  'ordinary': [
    SentencePair('He wore an ordinary shirt to the party.', 'Dia memakai kemeja biasa ke pesta itu.'),
    SentencePair('Ordinary days can still feel special.', 'Hari-hari biasa pun bisa terasa istimewa.'),
    SentencePair('This is no ordinary book; it changed my life.', 'Ini bukan buku biasa; buku ini mengubah hidupku.'),
  ],
  'reluctant': [
    SentencePair('She felt reluctant to speak in front of the class.', 'Dia enggan berbicara di depan kelas.'),
    SentencePair('I was reluctant to say goodbye.', 'Aku enggan mengucapkan selamat tinggal.'),
    SentencePair('The cat was reluctant to leave the warm sofa.', 'Kucing itu enggan meninggalkan sofa yang hangat.'),
  ],
  'resilient': [
    SentencePair('Children are often more resilient than we think.', 'Anak-anak sering lebih tangguh daripada yang kita kira.'),
    SentencePair('The town stayed resilient after the storm.', 'Kota itu tetap tangguh setelah badai.'),
    SentencePair('A resilient team learns from every mistake.', 'Tim yang tangguh belajar dari setiap kesalahan.'),
  ],
  'mindful': [
    SentencePair('Be mindful of your words when you are angry.', 'Berhati-hatilah dengan ucapanmu saat marah.'),
    SentencePair('She ate slowly and stayed mindful of every bite.', 'Dia makan perlahan dan sadar penuh pada setiap suapan.'),
    SentencePair('A mindful walk can clear your head.', 'Jalan santai penuh kesadaran bisa menjernihkan pikiran.'),
  ],
  'adaptable': [
    SentencePair('Cats are adaptable and settle in quickly.', 'Kucing mudah beradaptasi dan cepat betah.'),
    SentencePair('An adaptable worker can handle any task.', 'Pekerja yang mudah beradaptasi bisa menangani tugas apa pun.'),
    SentencePair('Stay adaptable when the weather changes.', 'Tetaplah mudah beradaptasi saat cuaca berubah.'),
  ],
  'grateful': [
    SentencePair('We are grateful for the rain after a long summer.', 'Kami bersyukur atas hujan setelah musim panas yang panjang.'),
    SentencePair('He was grateful that she listened.', 'Dia bersyukur karena dia mau mendengarkan.'),
    SentencePair('I feel grateful every time my family eats together.', 'Aku merasa bersyukur setiap kali keluargaku makan bersama.'),
  ],
  'convenient': [
    SentencePair('A bus stop near home is very convenient.', 'Halte dekat rumah sangat praktis.'),
    SentencePair('Is Monday a convenient time for you?', 'Apakah hari Senin waktu yang nyaman buatmu?'),
    SentencePair('Online banking is convenient for busy people.', 'Perbankan online praktis bagi orang sibuk.'),
  ],
  'reassure': [
    SentencePair('The doctor tried to reassure the worried parents.', 'Dokter berusaha menenangkan orang tua yang khawatir.'),
    SentencePair('A quick call can reassure your family.', 'Telepon singkat bisa menenangkan keluargamu.'),
    SentencePair('Her smile helped reassure the new student.', 'Senyumnya membantu menenangkan siswa baru itu.'),
  ],
  'spontaneous': [
    SentencePair('A spontaneous hug made her day.', 'Pelukan spontan membuat harinya indah.'),
    SentencePair('The best ideas are often spontaneous.', 'Ide terbaik sering datang spontan.'),
    SentencePair('They had a spontaneous picnic in the park.', 'Mereka berpiknik spontan di taman.'),
  ],
  'hesitate': [
    SentencePair('Do not hesitate to call me at night.', 'Jangan ragu menelepon aku malam hari.'),
    SentencePair('He did not hesitate to help a stranger.', 'Dia tidak ragu membantu orang asing.'),
    SentencePair('Why do you hesitate before every answer?', 'Mengapa kamu ragu sebelum setiap jawaban?'),
  ],
  'nostalgic': [
    SentencePair('Old photos make me feel nostalgic.', 'Foto lama membuatku bernostalgia.'),
    SentencePair('The smell of rain made her nostalgic for her village.', 'Bau hujan membuatnya rindu masa lalu di desanya.'),
    SentencePair('He felt nostalgic at the school reunion.', 'Dia merasa bernostalgia di reuni sekolah.'),
  ],
  'wholehearted': [
    SentencePair('They gave the team wholehearted support.', 'Mereka memberi dukungan sepenuh hati kepada tim.'),
    SentencePair('Her wholehearted laugh filled the room.', 'Tawanya yang tulus memenuhi ruangan.'),
    SentencePair('We need a wholehearted effort to finish on time.', 'Kita butuh usaha sepenuh hati agar selesai tepat waktu.'),
  ],
  'serendipity': [
    SentencePair('Meeting an old friend at the airport was serendipity.', 'Bertemu teman lama di bandara adalah kebetulan yang menyenangkan.'),
    SentencePair('Pure serendipity led her to her dream job.', 'Kebetulan yang menyenangkan membawanya ke pekerjaan impian.'),
    SentencePair('Some of the best discoveries happen by serendipity.', 'Beberapa penemuan terbaik terjadi karena kebetulan yang menyenangkan.'),
  ],
  'analyze': [
    SentencePair('Scientists analyze samples in the lab.', 'Para ilmuwan menganalisis sampel di laboratorium.'),
    SentencePair('Let us analyze the problem step by step.', 'Mari kita analisis masalah ini langkah demi langkah.'),
    SentencePair('You should analyze the question before you answer.', 'Kamu sebaiknya menganalisis pertanyaan sebelum menjawab.'),
  ],
  'evidence': [
    SentencePair('The police found new evidence at the scene.', 'Polisi menemukan bukti baru di lokasi.'),
    SentencePair('There is no evidence that the rumor is true.', 'Tidak ada bukti bahwa kabar itu benar.'),
    SentencePair('Good writers support ideas with evidence.', 'Penulis yang baik mendukung ide dengan bukti.'),
  ],
  'significant': [
    SentencePair('The new law brought a significant change.', 'Undang-undang baru membawa perubahan yang signifikan.'),
    SentencePair('The number of students who passed was significant.', 'Jumlah siswa yang lulus cukup signifikan.'),
    SentencePair('Sleep plays a significant role in learning.', 'Tidur berperan penting dalam belajar.'),
  ],
  'hypothesis': [
    SentencePair('Her hypothesis was proven wrong by the data.', 'Hipotesisnya terbantah oleh data.'),
    SentencePair('Write a hypothesis before you start the experiment.', 'Tulis hipotesis sebelum memulai eksperimen.'),
    SentencePair('The results support our hypothesis.', 'Hasilnya mendukung hipotesis kami.'),
  ],
  'contrast': [
    SentencePair('I like to contrast city life with village life.', 'Aku suka membandingkan kehidupan kota dengan desa.'),
    SentencePair('In contrast, the second plan costs less.', 'Sebaliknya, rencana kedua lebih murah.'),
    SentencePair('Teachers contrast old and new methods in class.', 'Guru membandingkan perbedaan metode lama dan baru di kelas.'),
  ],
  'derive': [
    SentencePair('We derive energy from food.', 'Kita memperoleh energi dari makanan.'),
    SentencePair('Many English words derive from Latin.', 'Banyak kata bahasa Inggris berasal dari bahasa Latin.'),
    SentencePair('You can derive the answer from the first clue.', 'Kamu bisa menyimpulkan jawabannya dari petunjuk pertama.'),
  ],
  'ambiguous': [
    SentencePair('His reply was ambiguous, so we asked again.', 'Jawabannya taksa, jadi kami bertanya lagi.'),
    SentencePair('The ending of the movie is ambiguous.', 'Akhir film itu ambigu.'),
    SentencePair('Avoid ambiguous words in a contract.', 'Hindari kata yang ambigu dalam kontrak.'),
  ],
  'substantiate': [
    SentencePair('Can you substantiate that statement with data?', 'Bisakah kamu menguatkan pernyataan itu dengan data?'),
    SentencePair('The report fails to substantiate its main claim.', 'Laporan itu gagal menguatkan klaim utamanya.'),
    SentencePair('Witnesses helped substantiate her story.', 'Para saksi membantu menguatkan ceritanya.'),
  ],
  'discrepancy': [
    SentencePair('We found a discrepancy between the two lists.', 'Kami menemukan ketidaksesuaian antara kedua daftar.'),
    SentencePair('The accountant explained the discrepancy in the bill.', 'Akuntan menjelaskan ketidaksesuaian dalam tagihan.'),
    SentencePair('Any discrepancy in the data must be checked.', 'Setiap ketidaksesuaian dalam data harus diperiksa.'),
  ],
  'deadline': [
    SentencePair('She worked all night to meet the deadline.', 'Dia bekerja semalaman untuk mengejar tenggat waktu.'),
    SentencePair('The deadline for the form was extended.', 'Tenggat waktu formulir diperpanjang.'),
    SentencePair('Missing a deadline can hurt your grade.', 'Melewatkan tenggat waktu bisa menurunkan nilaimu.'),
  ],
  'schedule': [
    SentencePair('Please schedule the meeting for Tuesday.', 'Tolong jadwalkan rapat untuk hari Selasa.'),
    SentencePair('I will schedule a dentist visit tomorrow.', 'Aku akan menjadwalkan kunjungan ke dokter gigi besok.'),
    SentencePair('They schedule training sessions every month.', 'Mereka menjadwalkan sesi pelatihan setiap bulan.'),
  ],
  'budget': [
    SentencePair('Our budget for the trip is small.', 'Anggaran perjalanan kami kecil.'),
    SentencePair('She plans her monthly budget carefully.', 'Dia merencanakan anggaran bulanannya dengan cermat.'),
    SentencePair('The project went over budget.', 'Proyek itu melebihi anggaran.'),
  ],
  'negotiate': [
    SentencePair('Workers negotiate for better pay.', 'Para pekerja bernegosiasi demi gaji yang lebih baik.'),
    SentencePair('You can negotiate the price at the market.', 'Kamu bisa menawar harga di pasar.'),
    SentencePair('Leaders negotiate to end the conflict.', 'Para pemimpin bernegosiasi untuk mengakhiri konflik.'),
  ],
  'stakeholder': [
    SentencePair('Each stakeholder wants a clear report.', 'Setiap pemangku kepentingan ingin laporan yang jelas.'),
    SentencePair('We asked every stakeholder for feedback.', 'Kami meminta masukan dari setiap pemangku kepentingan.'),
    SentencePair('A good manager listens to the stakeholder.', 'Manajer yang baik mendengarkan pemangku kepentingan.'),
  ],
  'revenue': [
    SentencePair('The shop’s revenue doubled this year.', 'Pendapatan toko itu berlipat dua tahun ini.'),
    SentencePair('Ticket sales are the main source of revenue.', 'Penjualan tiket adalah sumber pendapatan utama.'),
    SentencePair('The company reported lower revenue in March.', 'Perusahaan melaporkan pendapatan lebih rendah pada Maret.'),
  ],
  'leverage': [
    SentencePair('Small shops can leverage social media.', 'Toko kecil bisa memanfaatkan media sosial.'),
    SentencePair('She used her experience as leverage in the talks.', 'Dia memakai pengalamannya sebagai pengaruh dalam perundingan.'),
    SentencePair('Let’s leverage our team’s strengths.', 'Mari manfaatkan kekuatan tim kita.'),
  ],
  'scalable': [
    SentencePair('We need a scalable system for more users.', 'Kami butuh sistem yang dapat dikembangkan untuk lebih banyak pengguna.'),
    SentencePair('This design is simple and scalable.', 'Desain ini sederhana dan mudah dikembangkan.'),
    SentencePair('A scalable business can grow without big costs.', 'Bisnis yang dapat dikembangkan bisa tumbuh tanpa biaya besar.'),
  ],
  'mitigate': [
    SentencePair('Trees help mitigate the heat in the city.', 'Pohon membantu mengurangi panas di kota.'),
    SentencePair('We must mitigate the risk of delay.', 'Kita harus mengurangi risiko keterlambatan.'),
    SentencePair('Insurance can mitigate financial loss.', 'Asuransi dapat mengurangi kerugian finansial.'),
  ],
};
